-- Level meters and a scope for clojure-collider (the code lives in the library's nvim/ folder).
-- ;lm in a Clojure buffer opens and closes the split. It asks scsynth for the numbers directly, so
-- host and port are where scsynth is: the same :host and :port as the session's recipe. Change them
-- without restarting with  :ColliderMonitorConnect HOST PORT
return {
  {
    dir = vim.fn.expand("~/dev/ai/ports/super-colider/clojure-collider/nvim/collider-monitor"),
    name = "collider-monitor",
    ft = { "clojure" },
    config = function()
      require("collider_monitor").setup({
        host = "mymac", -- as in the recipe in the lessons
        port = 57150,
      })
    end,
  },
}
