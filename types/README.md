# uim-foundation:types

Experimental portable types. No external dependencies. Geographic calculations use a spherical Earth approximation and degrees/meters, not ellipsoidal geodesy; altitude is not included in distance. Public coordinate fields can hold invalid values; validate first. Colors provide RGBA, RGBA8 and HSVA conversion; nonfinite hue and NaN channels normalize to zero. Time uses Phobos SysTime, explicit UTC for Unix seconds; ISO input without zone follows Phobos local-time behavior. JSON adapters excluded. Decimal, money, quantities and checked nanosecond timestamps are not implemented.

Build/test: `dub build :types --compiler=ldc2`, `dub test :types --compiler=ldc2`.
