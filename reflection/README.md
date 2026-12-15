# uim-foundation:reflection

Experimental compile-time reflection utilities. No external dependencies. Initial supported metadata target: structs. No runtime reflection registry or generated persistence/HTTP adapters.

```d
import uim.foundation.reflection;
struct Product {
    @Identity @FieldName("product_id") int id;
    string name;
}
enum metadata = describeFields!Product();
static assert(metadata[0].externalName == "product_id");
static assert(fieldCount!Product == 2);
```

Build and test: `dub build :reflection --compiler=ldc2` and `dub test :reflection --compiler=ldc2`. Compiler type names are diagnostic, not stable serialization identifiers. The legacy isField predicate also accepts static variables and constants; use fieldNames for aggregate fields. isNullable now recognizes Phobos Nullable only. No automatic class inheritance traversal or property generation contract.
