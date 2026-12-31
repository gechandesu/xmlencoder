import xmlencoder as xml

struct Basic {
	foo int
	bar string
}

fn test_encode_basic() {
	doc := Basic{
		foo: 1
		bar: 'baz'
	}
	assert xml.encode(doc) == '<Basic><foo>1</foo><bar>baz</bar></Basic>'
}

fn test_encode_basic_with_defaults() {
	assert xml.encode(Basic{}) == '<Basic><foo>0</foo><bar></bar></Basic>'
}

struct Empty {}

fn test_encode_empty() {
	assert xml.encode(Empty{}) == '<Empty/>'
}

@[xml.Name: 'named']
struct Named {
	foo int    @[xml.Name: 'fooInt']
	bar string @[xml.Name: 'barStr']
}

fn test_encode_named() {
	doc := Named{
		foo: 1
		bar: 'baz'
	}
	assert xml.encode(doc) == '<named><fooInt>1</fooInt><barStr>baz</barStr></named>'
}

struct Bar {
	bar int
}

struct WithStructField {
	bar Bar
	baz f64
}

fn test_struct_field() {
	doc := WithStructField{
		bar: Bar{314}
		baz: 3.14
	}
	assert xml.encode(doc, prettify: true) == '
		<WithStructField>
		  <bar>
		    <bar>314</bar>
		  </bar>
		  <baz>3.14</baz>
		</WithStructField>
		'.trim_indent()
}

@[xml.Name: 'employee']
struct Employee {
	name       string
	age        int
	department string
}

fn test_encode_array_of_structs() {
	doc := [
		Employee{
			name:       'John Doe'
			age:        24
			department: 'R&D'
		},
		Employee{
			name:       'Jane Doe'
			age:        21
			department: 'Sales'
		},
	]
	assert xml.encode[[]Employee](doc, prettify: true) == '
		<employee>
		  <name>John Doe</name>
		  <age>24</age>
		  <department>R&amp;D</department>
		</employee>
		<employee>
		  <name>Jane Doe</name>
		  <age>21</age>
		  <department>Sales</department>
		</employee>'.trim_indent()
}

@[xml.Name: 'foo']
struct Anon {
	bar struct {
		hello int
		world int
	}
	baz struct {
		konnichiva int
		sekai      int
	} @[xml.Name: 'baZ']
}

fn test_encode_anon_struct() {
	assert xml.encode(Anon{}, prettify: true) == '
		<foo>
		  <bar>
		    <hello>0</hello>
		    <world>0</world>
		  </bar>
		  <baZ>
		    <konnichiva>0</konnichiva>
		    <sekai>0</sekai>
		  </baZ>
		</foo>'.trim_indent()
}

@[xml.Name: 'doc']
struct ComplexStruct {
	EmbedStruct
	name   string       @[xml.Name: 'documentName']
	nested NestedStruct @[xml.Name: 'nestedStruct']
	status Status
}

struct EmbedStruct {
	document_id int @[xml.Name: 'documentId']
}

struct NestedStruct {
	foo   int
	bar   []string
	baz   Baz @[xml.Name: 'baZ']
	empty Empty
}

@[xml.Name: 'BAzzz']
struct Baz {
	bytearray []u8
}

enum Status {
	unknown
	open
	closed
}

fn test_encode_complex_struct() {
	doc := ComplexStruct{
		document_id: 228
		name:        'Top Secret'
		nested:      NestedStruct{
			baz: Baz{[u8(0), 1, 2, 3, 4]}
		}
	}
	assert xml.encode(doc, prettify: true) == '
		<doc>
		  <EmbedStruct>
		    <documentId>228</documentId>
		  </EmbedStruct>
		  <documentName>Top Secret</documentName>
		  <nestedStruct>
		    <foo>0</foo>
		    <baZ>
		      <bytearray>0</bytearray>
		      <bytearray>1</bytearray>
		      <bytearray>2</bytearray>
		      <bytearray>3</bytearray>
		      <bytearray>4</bytearray>
		    </baZ>
		    <empty/>
		  </nestedStruct>
		  <status>unknown</status>
		</doc>'.trim_indent()
}

@[xml.Name: 'topology']
struct DocWithAttrs {
	sockets int @[xml.Attr]
	cores   int @[xml.Attr]
	threads int @[xml.Attr]
}

fn test_encode_xml_attrs() {
	assert xml.encode(DocWithAttrs{1, 4, 1}) == "<topology sockets='1' cores='4' threads='1'/>"
}

@[xml.Name: 'memory']
struct TextWithAttr {
	unit  string @[xml.Attr]
	value u64    @[xml.Text]
}

fn test_encode_chardata() {
	assert xml.encode(TextWithAttr{ unit: 'MiB', value: 10240 }) == "<memory unit='MiB'>10240</memory>"
}

struct CData {
	data string @[xml.CDATA]
}

fn test_encode_cdata() {
	assert xml.encode(CData{'R&D'}) == '<CData><![CDATA[R&D]]></CData>'
}

@[xml.Name: 'metadata']
@[xml.NS('meta', 'https://example.com/xmlns/meta')]
struct Metadata {
	key string
}

fn test_encode_xmlns() {
	assert xml.encode(Metadata{'foobar'}, prettify: true) == "
		<meta:metadata xmlns:meta='https://example.com/xmlns/meta'>
		  <meta:key>foobar</meta:key>
		</meta:metadata>".trim_indent()
}

@[xml.Name: 'metadata']
@[xml.NS('', 'https://example.com/xmlns/meta')]
struct MetadataEmptyPrefix {
	key string
}

fn test_encode_xmlns_empty_prefix() {
	assert xml.encode(MetadataEmptyPrefix{'foobar'}, prettify: true) == "
		<metadata xmlns='https://example.com/xmlns/meta'>
		  <key>foobar</key>
		</metadata>".trim_indent()
}

@[xml.Name: 'user']
struct User {
	first_name      string @[xml.Name: 'firstName']
	last_name       string @[xml.Name: 'lastName']
	age             int
	email           string
	email_confirmed bool @[xml.Attr; xml.Name: 'emailConfirmed']
	skipped         int  @[xml.Name: '-']
	also_skipped    int  @[skip]
}

fn test_named_attr() {
	doc := User{
		first_name:      'John'
		last_name:       'Doe'
		age:             27
		email:           'johndoe@example.com'
		email_confirmed: true
	}
	assert xml.encode(doc, prettify: true) == "
		<user emailConfirmed='true'>
		  <firstName>John</firstName>
		  <lastName>Doe</lastName>
		  <age>27</age>
		  <email>johndoe@example.com</email>
		</user>".trim_indent()
}
