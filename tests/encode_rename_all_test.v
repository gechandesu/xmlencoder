import xmlencoder

struct Address {
	zip_code int
}

@[xmlencoder.RenameAll: 'camelCase']
struct Camel {
	user_id      int @[xmlencoder.Attr]
	first_name   string
	age          int
	last_name    string @[xmlencoder.Name: 'surname']
	home_address Address
}

fn test_rename_all_camel_case() {
	doc := Camel{1, 'Ada', 36, 'Lovelace', Address{123}}
	// The struct name and the fields of nested structs keep their names.
	assert xmlencoder.encode(doc) == "<Camel userId='1'><firstName>Ada</firstName><age>36</age><surname>Lovelace</surname><homeAddress><zip_code>123</zip_code></homeAddress></Camel>"
}

@[xmlencoder.RenameAll: 'PascalCase']
struct Pascal {
	user_id    int @[xmlencoder.Attr]
	first_name string
	age        int
}

fn test_rename_all_pascal_case() {
	assert xmlencoder.encode(Pascal{1, 'Ada', 36}) == "<Pascal UserId='1'><FirstName>Ada</FirstName><Age>36</Age></Pascal>"
}

@[xmlencoder.Name: 'doc']
@[xmlencoder.NS('m', 'https://example.com/m')]
@[xmlencoder.RenameAll: 'camelCase']
struct Namespaced {
	doc_title string
}

fn test_rename_all_with_namespace() {
	assert xmlencoder.encode(Namespaced{'a'}) == "<m:doc xmlns:m='https://example.com/m'><m:docTitle>a</m:docTitle></m:doc>"
}

@[xmlencoder.RenameAll: 'unknown']
struct UnknownStyle {
	first_name string
}

fn test_rename_all_unknown_style_keeps_names() {
	assert xmlencoder.encode(UnknownStyle{'Ada'}) == '<UnknownStyle><first_name>Ada</first_name></UnknownStyle>'
}
