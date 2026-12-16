return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  build = ":TSUpdate",

  config = function()
    require("nvim-treesitter").setup()

    local installed = require("nvim-treesitter").get_installed()
    local ensure = {
      "lua", "vim", "vimdoc", "query",
      "python", "ruby",
      "markdown", "markdown_inline",
      "javascript", "typescript", "tsx",
      "json", "css", "html",
      "regex", "jsdoc",
    }

    local to_install = {}
    for _, lang in ipairs(ensure) do
      if not vim.list_contains(installed, lang) then
        table.insert(to_install, lang)
      end
    end

    if #to_install > 0 then
      require("nvim-treesitter").install(to_install)
    end
  end,
}
