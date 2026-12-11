-- Direct lookups against the codebase-memory-mcp graph, results in the quickfix list.
local M = {}

local function cli(tool, args, cb)
  vim.system({ "codebase-memory-mcp", "cli", tool, vim.json.encode(args) }, { text = true }, function(res)
    local ok, data = pcall(vim.json.decode, res.stdout or "")
    vim.schedule(function()
      cb(ok and data or nil)
    end)
  end)
end

-- The graph names projects itself, so match on the indexed root path.
local function project(root, cb)
  cli("list_projects", vim.empty_dict(), function(data)
    for _, p in ipairs(data and data.projects or {}) do
      if p.root_path == root then
        return cb(p.name)
      end
    end
    vim.notify("codebase-memory: " .. root .. " is not indexed (<leader>mi)", vim.log.levels.WARN)
  end)
end

---@param dir "callers"|"callees"
function M.calls(dir)
  local sym, root = vim.fn.expand("<cword>"):gsub("'", ""), LazyVim.root()
  local query = dir == "callers"
      and ("MATCH (a)-[:CALLS]->(b {name:'%s'}) RETURN a.name, a.file_path, a.start_line LIMIT 200"):format(sym)
    or ("MATCH (a {name:'%s'})-[:CALLS]->(b) RETURN b.name, b.file_path, b.start_line LIMIT 200"):format(sym)
  project(root, function(name)
    cli("query_graph", { project = name, query = query }, function(data)
      local items = {}
      for _, r in ipairs(data and data.rows or {}) do
        items[#items + 1] = { filename = root .. "/" .. r[2], lnum = tonumber(r[3]) or 1, text = r[1] }
      end
      if #items == 0 then
        return vim.notify(("codebase-memory: no %s of %s"):format(dir, sym))
      end
      vim.fn.setqflist({}, " ", { title = ("%s of %s"):format(dir, sym), items = items })
      vim.cmd.copen()
    end)
  end)
end

function M.index()
  local root = LazyVim.root()
  vim.notify("codebase-memory: indexing " .. root)
  cli("index_repository", { repo_path = root }, function(data)
    vim.notify("codebase-memory: " .. (data and "indexed " .. root or "indexing failed"))
  end)
end

-- stylua: ignore start
vim.keymap.set("n", "<leader>mc", function() M.calls("callers") end, { desc = "Callers (codebase-memory)" })
vim.keymap.set("n", "<leader>mC", function() M.calls("callees") end, { desc = "Callees (codebase-memory)" })
vim.keymap.set("n", "<leader>mi", M.index, { desc = "Index Repo (codebase-memory)" })
-- stylua: ignore end

return M
