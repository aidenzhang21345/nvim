return {
  "nvim-mini/mini.indentscope",
  version = false,
  event = { "BufReadPre", "BufNewFile" },
  opts = function(_, opts)
    local indentscope = require("mini.indentscope")
    opts.draw = {
      -- Delay (in ms) before animation starts (default is 100)
      delay = 0,

      -- Option A: Set a fixed total duration regardless of scope height (in ms)
      animation = indentscope.gen_animation.quadratic({
        easing = "out",
        duration = 25,
        unit = "total",
      }),

      -- Option B: Set milliseconds per step/line (default is linear at 20ms/step)
      -- animation = indentscope.gen_animation.linear({ duration = 5, unit = "step" }),

      -- Option C: Disable animation completely (instant draw)
      -- animation = indentscope.gen_animation.none(),
    }
  end,
}
