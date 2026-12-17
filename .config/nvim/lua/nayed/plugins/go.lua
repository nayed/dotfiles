require('go').setup {
  -- Run :GoTest, :GoRun, :GoCoverage, etc. in a guihua floating terminal
  -- instead of the quickfix list (defaults to false).
  run_in_floaterm = true,
  floaterm = {
    posititon = 'auto', -- (sic: go.nvim's key is misspelled) top|bottom|left|right|center|auto
    width = 0.45,
    height = 0.98,
    title_colors = 'gruv_light',
  },
}

-- Patch :GoCheat. Upstream runs `curl` without `-s`, so curl's progress meter
-- ends up in the float, and it drops the first 3 lines assuming they are that
-- meter, which cuts off the start of the answer.
require('go.chtsh').run = function(query)
  query = query or vim.fn.expand('<cword>')
  require('go.runner').run({ 'curl', '-s', 'cht.sh/go/' .. query .. '?T' }, {
    -- Don't dump the answer into the location list + "run lopen" notification
    setloclist = false,
    on_exit = function(code, signal, output)
      if code ~= 0 or signal ~= 0 then
        vim.schedule(function()
          vim.notify('GoCheat: curl failed (code ' .. code .. ')', vim.log.levels.ERROR)
        end)
        return
      end
      vim.schedule(function()
        local data = require('go.utils').handle_job_data(vim.split(output, '\n'))
        if not data or #data == 0 then
          vim.notify('GoCheat: no result for ' .. query)
          return
        end
        local TextView = require('guihua.textview')
        local win = TextView:new({
          loc = 'top_center',
          syntax = 'go',
          rect = { height = #data, pos_x = 0, pos_y = 4 },
          data = data,
          enter = true,
        })
        win:on_draw(data)
        -- guihua leaves its own generic `guihua` syntax on the buffer (keywords
        -- such as "and", "as", "with" highlighted everywhere, even in comments),
        -- so swap it for real Go treesitter highlighting.
        if win.buf and vim.api.nvim_buf_is_valid(win.buf) then
          vim.bo[win.buf].syntax = ''
          pcall(vim.treesitter.start, win.buf, 'go')
        end
      end)
    end,
  })
end
