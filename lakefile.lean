import Lake
open Lake DSL

package «axis_aligned_rect» where
  version := v!"0.1.0"

@[default_target]
lean_lib «Main» where
  -- Add library configuration options here

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "v4.14.0-rc1"
