-- Bounded LRU cache for CPU pixel buffers or caller-owned values.
local M = {}
local Cache = {}
Cache.__index=Cache
local function valid(n) return type(n)=="number" and n>=0 and n<math.huge and n%1==0 end
function M.new(max_entries,max_bytes)
    assert(valid(max_entries) and valid(max_bytes),"invalid cache limits")
    return setmetatable({entries={},count=0,bytes=0,clock=0,max_entries=max_entries,max_bytes=max_bytes},Cache)
end
function Cache:get(key)
    local e=self.entries[key]
    if not e then return nil end
    self.clock=self.clock+1
    e.used=self.clock
    return e.value
end
function Cache:remove(key)
    local e=self.entries[key]
    if not e then return false end
    self.entries[key]=nil
    self.count=self.count-1
    self.bytes=self.bytes-e.bytes
    return true
end
function Cache:put(key,value,bytes)
    assert(type(key)=="string" and value~=nil and valid(bytes),"invalid cache entry")
    if self.max_entries==0 or bytes>self.max_bytes then return false end
    self:remove(key)
    while self.count>=self.max_entries or self.bytes+bytes>self.max_bytes do
        local oldest,stamp
        for k,e in pairs(self.entries) do
            if not stamp or e.used<stamp then oldest,stamp=k,e.used end
        end
        self:remove(oldest)
    end
    self.clock=self.clock+1
    self.entries[key]={value=value,bytes=bytes,used=self.clock}
    self.count=self.count+1
    self.bytes=self.bytes+bytes
    return true
end
function Cache:clear()
    self.entries={}
    self.count,self.bytes,self.clock=0,0,0
end
return M
