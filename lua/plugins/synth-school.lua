-- :SynthSchool, the clojure-collider lessons (the code lives in the library's school/ folder)
return {
  {
    dir = vim.fn.expand("~/dev/ai/ports/super-colider/clojure-collider/school"),
    name = "synth-school",
    lazy = false,
    config = function()
      require("synth_school").setup()
    end,
  },
}
