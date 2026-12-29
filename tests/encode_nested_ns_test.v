import xmlencoder

@[xmlencoder.NS('a', 'https://example.com/a')]
struct Inner {
	x int
}

struct Plain {
	y int
}

@[xmlencoder.NS('b', 'https://example.com/b')]
struct Outer {
	inner  Inner
	list   []Inner
	option ?Inner
	plain  Plain
	num    int
}

fn test_nested_namespace_replaces_parent_prefix() {
	doc := Outer{
		list:   [Inner{1}]
		option: Inner{2}
	}
	assert xmlencoder.encode(doc, prettify: true) == "
		<b:Outer xmlns:b='https://example.com/b'>
		  <a:inner xmlns:a='https://example.com/a'>
		    <a:x>0</a:x>
		  </a:inner>
		  <a:list xmlns:a='https://example.com/a'>
		    <a:x>1</a:x>
		  </a:list>
		  <a:option xmlns:a='https://example.com/a'>
		    <a:x>2</a:x>
		  </a:option>
		  <b:plain>
		    <y>0</y>
		  </b:plain>
		  <b:num>0</b:num>
		</b:Outer>".trim_indent()
}
