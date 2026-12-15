# uim-foundation:strings

Canonical portable string operations. No external or internal package dependencies. Technical naming (NameStyle, tryFormatName) is a strict ASCII policy; migrated helpers preserve legacy contracts. Generic array conversion remains available through the explicit convert module. Core paths reexport the same declarations for compatibility.

Build: dub build :strings --compiler=ldc2
Test: dub test :strings --compiler=ldc2
