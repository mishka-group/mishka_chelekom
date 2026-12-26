# SPDX-FileCopyrightText: 2026 Mishka Group contributors <https://github.com/mishka-group/mishka_chelekom/graphs/contributors>
#
# SPDX-License-Identifier: Apache-2.0

# ExDNA's disable comments reach only `def`/`defp`/`defmacro` (ExDNA.AST.Annotator), never a DSL
# declaration, so the declarations below are skipped by name; logic is never skipped.
#
#   * `use`: a `use Ash.Resource, …` header names the same repo, domain, data layer, authorizer
#     and extensions in every resource; it is the declaration Ash asks for, not logic to share.
#   * `policies`: two resources with the same access shape check different permission lists
#     (`@read`/`@write` hold other values in each); ExDNA reads attributes by name only, so it
#     sees one block where Ash checks two.
#   * `field`: a gervaz form or table field, or a guarded_struct field, is one declared input;
#     two forms that pick the same site declare the same options, as gervaz asks. What such
#     fields share as behaviour lives in functions.
%{excluded_macros: [:use, :policies, :field]}
