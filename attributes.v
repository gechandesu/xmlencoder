module xmlencoder

// Name sets the XML name of a struct or a field: `@[xmlencoder.Name: 'user']`.
// `@[xmlencoder.Name: '-']` on a field leaves the field out, like `@[skip]`.
@[attribute]
pub struct Name {
pub:
	name string
}

// NS sets the XML namespace of a struct:
// `@[xmlencoder.NS('prefix', 'https://example.com/xmlns')]`.
// It is ignored if the prefix or the URI is empty. The URI is not validated.
@[attribute: 'struct']
pub struct NS {
pub:
	prefix string
	uri    string
}

// RenameAll renames every field of a struct: `@[xmlencoder.RenameAll: 'camelCase']`.
// The styles are `camelCase` and `PascalCase`, any other value keeps the names
// as is. `Name` on a field takes precedence.
@[attribute: 'struct']
pub struct RenameAll {
pub:
	how string
}

// Attr writes a field as an XML attribute of the parent element.
@[attribute: 'field']
pub struct Attr {}

// CDATA writes a field as character data wrapped in `<![CDATA[ ... ]]>`.
@[attribute: 'field']
pub struct CDATA {}

// Text writes a field as escaped character data, without an element around it.
@[attribute: 'field']
pub struct Text {}

// Comment writes a field as an XML comment. The value must not contain `--`.
@[attribute: 'field']
pub struct Comment {}
