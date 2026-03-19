return {
  "eandrju/cellular-automaton.nvim",
  cmd = "CellularAutomaton",
  keys = {
    {
      "<leader>mr",
      "<cmd>CellularAutomaton make_it_rain<cr>",
      desc = "Matrix Rain",
    },
    {
      "<leader>ml",
      "<cmd>CellularAutomaton game_of_life<cr>",
      desc = "Game of Life",
    },
    {
      "<leader>ms",
      "<cmd>CellularAutomaton scramble<cr>",
      desc = "Scramble",
    },
  },
}
