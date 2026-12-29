import xmlencoder

struct Inner {
	id int
}

struct Options {
	str    ?string
	num    ?int
	float  ?f64
	flag   ?bool
	inner  ?Inner
	list   ?[]string
	status ?Status
}

enum Status {
	unknown
	open
}

fn test_encode_none_fields() {
	assert xmlencoder.encode(Options{}) == '<Options/>'
	assert xmlencoder.encode(Options{}, prettify: true) == '<Options/>'
}

fn test_encode_set_fields() {
	doc := Options{
		str:    'R&D'
		num:    42
		float:  1.5
		flag:   true
		inner:  Inner{7}
		list:   ['a', 'b']
		status: .open
	}
	assert xmlencoder.encode(doc, prettify: true) == '
		<Options>
		  <str>R&amp;D</str>
		  <num>42</num>
		  <float>1.5</float>
		  <flag>true</flag>
		  <inner>
		    <id>7</id>
		  </inner>
		  <list>a</list>
		  <list>b</list>
		  <status>open</status>
		</Options>'.trim_indent()
}

fn test_encode_set_zero_values() {
	doc := Options{
		str:  ''
		num:  0
		flag: false
	}
	assert xmlencoder.encode(doc) == '<Options><str></str><num>0</num><flag>false</flag></Options>'
}

fn test_encode_partially_set_prettify() {
	assert xmlencoder.encode(Options{ num: 1 }, prettify: true) == '
		<Options>
		  <num>1</num>
		</Options>'.trim_indent()
}

struct OptionAttr {
	id    ?int    @[xmlencoder.Attr]
	title ?string @[xmlencoder.Attr; xmlencoder.Name: 'docTitle']
}

fn test_encode_option_attr() {
	assert xmlencoder.encode(OptionAttr{}) == '<OptionAttr/>'
	assert xmlencoder.encode(OptionAttr{ id: 0 }) == "<OptionAttr id='0'/>"
	assert xmlencoder.encode(OptionAttr{ id: 1, title: 'a&b' }) == "<OptionAttr id='1' docTitle='a&amp;b'/>"
}

struct OptionText {
	value ?string @[xmlencoder.Text]
}

fn test_encode_option_text() {
	assert xmlencoder.encode(OptionText{}) == '<OptionText/>'
	assert xmlencoder.encode(OptionText{'R&D'}) == '<OptionText>R&amp;D</OptionText>'
}

struct OptionCdata {
	value ?string @[xmlencoder.CDATA]
}

fn test_encode_option_cdata() {
	assert xmlencoder.encode(OptionCdata{}) == '<OptionCdata/>'
	assert xmlencoder.encode(OptionCdata{'R&D'}) == '<OptionCdata><![CDATA[R&D]]></OptionCdata>'
}

struct OptionComment {
	value ?string @[xmlencoder.Comment]
}

fn test_encode_option_comment() {
	assert xmlencoder.encode(OptionComment{}) == '<OptionComment/>'
	assert xmlencoder.encode(OptionComment{'hi'}) == '<OptionComment><!-- hi --></OptionComment>'
}

fn test_encode_top_level_option() {
	assert xmlencoder.encode(?int(5)) == '<int>5</int>'
	assert xmlencoder.encode(?int(none)) == ''
	assert xmlencoder.encode(?int(none), prettify: true) == ''
}

fn test_encode_array_of_options() {
	assert xmlencoder.encode([?int(1), none, ?int(3)]) == '<int>1</int><int>3</int>'
}
