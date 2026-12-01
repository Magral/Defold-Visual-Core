import hashlib
import json
import pathlib
import subprocess
import tempfile

from render import render

ROOT = pathlib.Path(__file__).parent


def run(*args, cwd=None):
    return subprocess.check_output(args, cwd=cwd, text=True).strip()


def sync(repo, base, standard):
    with tempfile.TemporaryDirectory() as directory:
        run("git", "clone", "--quiet", "--depth=1", "--single-branch", "--branch", base,
            f"https://github.com/{repo}.git", directory)
        path = pathlib.Path(directory) / "AGENTS.md"
        if path.is_symlink():
            raise ValueError("AGENTS.md должен быть обычным файлом")
        current = path.read_bytes() if path.exists() else b""
        expected = render(current, standard)
        if expected == current:
            print(f"{repo} ({base}) — актуально", flush=True)
            return

        digest = hashlib.sha256(standard).hexdigest()[:16]
        branch = f"defold-standard/sync-{digest}"
        prs = json.loads(run("gh", "pr", "list", "--repo", repo, "--base", base,
                             "--head", branch, "--json", "url"))
        if prs:
            print(prs[0]["url"], flush=True)
            return
        remote = run("git", "ls-remote", "--heads", "origin", branch, cwd=directory)
        if not remote:
            path.write_bytes(expected)
            run("git", "switch", "-c", branch, cwd=directory)
            run("git", "add", "--", "AGENTS.md", cwd=directory)
            run("git", "-c", "user.name=Defold Standard",
                "-c", "user.email=41898282+github-actions[bot]@users.noreply.github.com",
                "commit", "-m", "Синхронизировать стандарт Defold", cwd=directory)
            run("git", "push", "origin", f"HEAD:refs/heads/{branch}", cwd=directory)
        else:
            run("git", "fetch", "--depth=1", "origin", branch, cwd=directory)
            remote_agents = subprocess.check_output(
                ("git", "show", "FETCH_HEAD:AGENTS.md"), cwd=directory)
            if remote_agents != expected:
                raise ValueError(f"Ветка {branch} уже существует с другим AGENTS.md")
        print(run("gh", "pr", "create", "--repo", repo, "--base", base, "--head", branch,
                  "--title", "Синхронизировать стандарт Defold",
                  "--body", "Обновлён управляемый блок AGENTS.md из Defold-Visual-Core. "
                            "Проверка стандартов запускается в целевом репозитории."), flush=True)


def main():
    registry = json.loads((ROOT / "projects.json").read_text())
    standard = (ROOT / "STANDARD.md").read_bytes()
    failures = []
    for repo, base in registry.items():
        try:
            sync(repo, base, standard)
        except (OSError, ValueError, subprocess.CalledProcessError) as error:
            failures.append(repo)
            print(f"{repo} ({base}) — {error}", flush=True)
    if failures:
        raise SystemExit("Синхронизация завершилась с ошибками: " + ", ".join(failures))


if __name__ == "__main__":
    main()
