import xmlencoder

enum Level {
	low
	high
}

struct Point {
	x int
	y int = 5
}

struct OmitEmpty {
	str    string @[omitempty]
	num    int    @[omitempty]
	float  f64    @[omitempty]
	flag   bool   @[omitempty]
	list   []int  @[omitempty]
	level  Level  @[omitempty]
	point  Point  @[omitempty]
	option ?int   @[omitempty]
	attr   string @[omitempty; xmlencoder.Attr]
	text   string @[omitempty; xmlencoder.Text]
	cdata  string @[omitempty; xmlencoder.CDATA]
	note   string @[omitempty; xmlencoder.Comment]
}

fn test_omitempty_leaves_out_empty_values() {
	assert xmlencoder.encode(OmitEmpty{}) == '<OmitEmpty/>'
	assert xmlencoder.encode(OmitEmpty{ option: 0 }) == '<OmitEmpty/>'
}

fn test_omitempty_keeps_values() {
	doc := OmitEmpty{
		str:    'a'
		num:    1
		float:  0.5
		flag:   true
		list:   [0]
		level:  .high
		point:  Point{1, 2}
		option: 3
		attr:   'b'
		text:   'c'
		cdata:  'd'
		note:   'e'
	}
	assert xmlencoder.encode(doc) == "<OmitEmpty attr='b'><str>a</str><num>1</num><float>0.5</float><flag>true</flag><list>0</list><level>high</level><point><x>1</x><y>2</y></point><option>3</option>c<![CDATA[d]]><!-- e --></OmitEmpty>"
}

@[xmlencoder.Name: 'doc']
struct Skipped {
	id     int
	hidden string @[skip]
}

@[xmlencoder.Name: 'doc']
struct Dashed {
	id     int
	hidden string @[xmlencoder.Name: '-']
}

fn test_skip_and_dash_are_equivalent() {
	skipped := xmlencoder.encode(Skipped{1, 'secret'})
	assert skipped == '<doc><id>1</id></doc>'
	assert xmlencoder.encode(Dashed{1, 'secret'}) == skipped
}

struct AllSkipped {
	foo int    @[skip]
	bar string @[xmlencoder.Name: '-']
	baz int    @[skip; xmlencoder.Attr]
}

fn test_all_fields_skipped() {
	assert xmlencoder.encode(AllSkipped{1, 'a', 2}) == '<AllSkipped/>'
}

struct WithComment {
	note string @[xmlencoder.Comment]
}

fn test_encode_comment() {
	assert xmlencoder.encode(WithComment{'Hello, World!'}) == '<WithComment><!-- Hello, World! --></WithComment>'
}
