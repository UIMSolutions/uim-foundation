# UIM Foundation INI

Dependency-free INI document parsing and canonical serialization for D. Experimental 0.1 profile, independent of the filesystem, application framework and network.

```d
import uim.foundation.ini : parseIni, serializeIni;
auto config = parseIni("[database]\nport=5432\n");
string port;
assert(config.tryGet("database", "port", port) && port == "5432");
assert(serializeIni(config) == "[database]\nport=5432\n");
```

See [INI configuration profile](../docs/architecture/ini-configuration-specification-0.1.md) for grammar, limits and migration compatibility. Run `dub test :ini --compiler=ldc2` or `dub test :ini --compiler=dmd` from Foundation root.
