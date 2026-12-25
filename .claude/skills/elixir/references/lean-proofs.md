# Lean proofs with Lynx

Use this method to set up Lynx in a Mix project or to prove a property of its
Elixir code. Start with one function and one law. For setup alone, run the
Elixir example from the selected Lynx release in a scratch copy of the target
project. For a read-only request, follow the main skill's scratch-copy procedure
for checks that write.

## Understand

1. Identify the project, the function, and the property. Start with a pure
   function when possible. Choose a property from the caller contract, such as
   a round trip or an invariant. Identify the valid inputs and edge cases.
2. Check whether the project already has Lynx, a `lean-toolchain` file, or proof
   tests. Use the locked Lynx version and read its documentation. For a new
   setup, select a released version that supports the project's Elixir and OTP
   versions. See the [Lynx releases on Hex](https://hex.pm/packages/lynx).

## Write

1. For a new setup, add the selected `:lynx` version to the target
   application's `mix.exs` with `only: :test`. Follow the main skill's rules
   for dependency installation. Use Elan with `lake` on `PATH`.
   At the Mix lockfile root, use the exact `lean-toolchain` entry from the
   selected Lynx release. If the existing pin differs, check which Lynx release
   can use it before changing a toolchain shared with other code. For example,
   Lynx `0.2.0` uses `leanprover/lean4:v4.36.0`. See the
   [toolchain file for Lynx 0.2.0](https://github.com/josevalim/lynx/blob/v0.2.0/lean-toolchain).
2. From the target Mix project, check `elixir --version` and `lake --version`.
   For a new setup, run `MIX_ENV=test mix deps.get` to fetch the dependency
   and update `mix.lock`. Use `MIX_ENV=test mix help Lynx` to read the installed
   instructions. If Mix cannot load the module docs yet, run
   `MIX_ENV=test mix deps.compile lynx` and try again.
3. Follow the project's test layout or put the proof in `test/laws/`. Add
   `use Lynx.Case` after `use ExUnit.Case`. Declare a `law` in a `laws` block.
   Use `requires:` for the input conditions, `expects:` for the property, and
   `proof: ~LEAN"..."` for Lean tactics. Call the actual project function in the
   law. See the [Lynx 0.2.0 Elixir example](https://github.com/josevalim/lynx/blob/v0.2.0/README.md#elixir).
4. Check the input conditions against the contract. Use representative valid
   inputs, including boundaries, to check that they admit the intended domain.
   Keep those conditions and the expected result fixed while writing the proof.
   Resolve any proposed contract change with the user. Close every Lean goal
   without `sorry`, `native_decide`, or new axioms.

## Verify

1. Run `mix test <proof-test-file>` from the Mix project and confirm that
   ExUnit ran the expected laws group. For all law groups, run
   `mix test --only laws`. Run the existing tests for the code as well.
2. If the proof fails, read the generated `.lean` files at the path in the
   failure report. Use `LYNX_DEBUG=lean` to inspect the generated code when the
   installed release supports it. Check the law with a concrete input to see
   if it is false. For a failed translation, identify the unsupported call or
   runtime feature. Keep reachable code in the translation. Use integration
   tests for behavior that depends on external systems.
3. Report the exact law, input domain, versions, test command, and result.
   A passing law covers the stated property of the translated code in Lynx's
   model. For concurrent code, `expects:` applies to every modeled run.
   `reaches:`, when available, establishes that a modeled run can reach the
   outcome. Report skipped checks and uncovered behavior. Run the laws again
   after changes to the code, its dependencies, or the toolchain.
