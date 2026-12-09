return {
  "smnatale/remark.nvim",
  cmd = {
    "RemarkClear",
    "RemarkComment",
    "RemarkComments",
    "RemarkDelete",
    "RemarkDone",
    "RemarkEdit",
    "RemarkExport",
    "RemarkStart",
    "RemarkView",
  },
  keys = {
    {
      "<leader>rc",
      "<cmd>RemarkComment<cr>",
      mode = { "n", "x" },
      desc = "Review: add comment",
    },
    { "<leader>rf", "<cmd>RemarkComment!<cr>", desc = "Review: comment on file" },
    { "<leader>rd", "<cmd>RemarkDone<cr>", desc = "Review: copy comments" },
    { "<leader>rl", "<cmd>RemarkComments<cr>", desc = "Review: list comments" },
    { "<leader>rv", "<cmd>RemarkView<cr>", desc = "Review: view comments" },
  },
  opts = {},
}
