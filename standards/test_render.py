import unittest

from render import END, START, render


class RenderTests(unittest.TestCase):
    def test_initial_migration_preserves_existing_instructions(self):
        original = "# Правила игры\r\n\r\nСохранять референсы.".encode()
        result = render(original, b"Standard 1")
        self.assertTrue(result.endswith(original))
        self.assertEqual(render(result, b"Standard 1"), result)
        self.assertIn(b"## " + "Правила проекта".encode(), render(b"", b"Standard 1"))

    def test_update_preserves_both_sides(self):
        initial = b"# Project\r\n\r\n" + START + b"\r\nold\r\n" + END + b"\r\nlocal\r\n"
        updated = render(initial, b"new\n")
        self.assertTrue(updated.startswith(b"# Project\r\n\r\n"))
        self.assertTrue(updated.endswith(END + b"\r\nlocal\r\n"))
        self.assertEqual(render(updated, b"new\n"), updated)

    def test_malformed_blocks_are_rejected(self):
        for text in (START, END, END + b"\n" + START, START + b"\n" + START + b"\n" + END):
            with self.subTest(text=text), self.assertRaises(ValueError):
                render(text, b"Standard 1")
