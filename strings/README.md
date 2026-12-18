# uim-foundation:strings

Canonical portable string operations. No external or internal package dependencies. Technical naming (NameStyle, tryFormatName) is a strict ASCII policy; migrated helpers preserve legacy contracts. Uppercasing and ordered trimming (scalar/array, both/left/right) are owned here; use the explicit string module or package exports. Generic array conversion remains available through the explicit convert module. Core paths reexport the same declarations for compatibility.

Build: dub build :strings --compiler=ldc2
Test: dub test :strings --compiler=ldc2
