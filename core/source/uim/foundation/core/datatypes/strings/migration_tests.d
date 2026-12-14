module uim.foundation.core.datatypes.strings.migration_tests;
import uim.foundation.core : camelize, pascalize, classify, humanize, underscore, delimit, pluralize, pluralizeCount, singularize, lower, capitalize;
unittest {
    assert(camelize("") == "");
    assert(pascalize("") == "");
    assert(camelize("purchase_order") == "purchaseOrder");
    assert(pascalize("purchase_order") == "PurchaseOrder");
    assert(classify("people") == "person");
    assert(humanize("purchase_order_id") == "Purchase order");
    assert(underscore("purchase-order") == "purchase_order");
    assert(delimit("purchase order", ".") == "purchase.order");
    assert(pluralize("CHILD") == "children");
    assert(singularize("children") == "child");
    assert(pluralizeCount(0, "cat") == "cats");
    assert(lower("ABC") == "abc");
    assert(capitalize(["hello"]) == ["Hello"]);
}
