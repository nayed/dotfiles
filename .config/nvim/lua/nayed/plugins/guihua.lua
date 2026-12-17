-- Must be defined BEFORE vim.pack.add(), so it catches the first install
vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('nayed_guihua_build', { clear = true }),
  callback = function(ev)
    local data = ev.data
    if data.spec.name == 'guihua.lua' and (data.kind == 'install' or data.kind == 'update') then
      local fzy_dir = data.path .. '/lua/fzy'
      vim.system({ 'make' }, { cwd = fzy_dir }, function(res)
        vim.schedule(function()
          if res.code == 0 then
            vim.notify('guihua: fzy built', vim.log.levels.INFO)
          else
            vim.notify('guihua: fzy build failed\n' .. (res.stderr or ''), vim.log.levels.ERROR)
          end
        end)
      end)
    end
  end,
})
