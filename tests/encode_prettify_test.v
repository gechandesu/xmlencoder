import xmlencoder

struct Memory {
	unit  string @[xmlencoder.Attr]
	value int    @[xmlencoder.Text]
}

struct Script {
	code string @[xmlencoder.CDATA]
}

struct Child {
	id int
}

struct Mixed {
	text  string @[xmlencoder.Text]
	child Child
	note  string @[xmlencoder.Comment]
}

struct Doc {
	note   string @[xmlencoder.Comment]
	memory Memory
	script Script
	mixed  Mixed
	last   int
}

fn test_prettify_does_not_change_character_data() {
	assert xmlencoder.encode(Memory{'MiB', 1}, prettify: true) == "<Memory unit='MiB'>1</Memory>"
	assert xmlencoder.encode(Script{'a'}, prettify: true) == '<Script><![CDATA[a]]></Script>'
}

fn test_prettify_nested_character_data_and_comments() {
	doc := Doc{
		note:   'top'
		memory: Memory{'MiB', 1}
		script: Script{'a < b'}
		mixed:  Mixed{'hi', Child{1}, 'in'}
		last:   2
	}
	assert xmlencoder.encode(doc, prettify: true) == "
		<Doc>
		  <!-- top -->
		  <memory unit='MiB'>1</memory>
		  <script><![CDATA[a < b]]></script>
		  <mixed>hi<child><id>1</id></child><!-- in --></mixed>
		  <last>2</last>
		</Doc>".trim_indent()
}

struct OptionalText {
	text ?string @[xmlencoder.Text]
	id   int
}

fn test_prettify_when_text_is_left_out() {
	assert xmlencoder.encode(OptionalText{}, prettify: true) == '
		<OptionalText>
		  <id>0</id>
		</OptionalText>'.trim_indent()
}
