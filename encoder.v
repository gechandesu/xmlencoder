module xmlencoder

import encoding.xml
import strings

// encode encodes the given value `val` into XML document.
pub fn encode[T](val T, options EncoderOptions) string {
	mut e := Encoder{
		EncoderOptions: options
		builder:        strings.new_builder(1024)
	}
	e.encode_value(val, none, '')
	if e.prettify {
		// Delete extra `\n` at end in prettify print mode
		e.builder.go_back(1)
	}
	return e.str()
}

@[params]
pub struct EncoderOptions {
pub:
	prettify bool
	prefix   string
	indent   string = '  '
}

struct Encoder {
	EncoderOptions
mut:
	builder strings.Builder
	level   int
	// inline is set inside elements with character data, where whitespace added
	// by prettify print mode would become a part of the data.
	inline bool
}

fn (mut e Encoder) str() string {
	return e.builder.str()
}

// encode_value writes `val` as an XML element. `parent_prefix` is the namespace prefix
// of the struct that holds the value, or an empty string.
fn (mut e Encoder) encode_value[T](val T, tagname ?string, parent_prefix string) {
	// Options come first: the checks below also hold for an option of a matching type.
	$if T is $option {
		if val != none {
			e.encode_value(unwrap_option(val), tagname, parent_prefix)
		}
		return
	} $else $if T is $array {
		// Every element writes its own line ending.
		for v in val {
			e.encode_value(v, tagname, parent_prefix)
		}
		return
	} $else $if T is $struct {
		e.encode_struct(val, tagname, parent_prefix)
	} $else {
		name := qualified_name(parent_prefix, tagname or { typeof[T]().name })
		e.builder.write_string(e.make_prefix() + opentag(name))
		e.builder.write_string(xml.escape_text(value_text(val)))
		e.builder.write_string(closetag(name))
	}
	e.end_line()
}

fn (mut e Encoder) encode_struct[T](val T, tagname ?string, parent_prefix string) {
	line_prefix := e.make_prefix()
	// Use the struct name as XML element name if it is not set by the `Name` attribute.
	// This also makes sense for embedded structs.
	mut xml_name := T.name
	mut ns_prefix := ''
	mut ns_uri := ''
	mut rename_how := ''
	$for attr in T.attributes {
		$if attr is Name {
			if attr.name != '' {
				xml_name = attr.name
			}
		}
		$if attr is NS {
			ns_prefix = attr.prefix
			ns_uri = attr.uri
		}
		$if attr is RenameAll {
			rename_how = attr.how
		}
	}
	// For fields whose type is also a struct, a different name can be specified
	// via an attribute. The tag name from the field attribute takes precedence
	// over the struct attribute. So override xml_name here!
	if tagname != none {
		xml_name = tagname
	}
	// Start collecting attributes for XML node.
	mut xml_attrs := []string{}

	// Apply XML Namespace. The own namespace of the struct takes precedence over
	// the namespace of the parent struct.
	has_ns := ns_uri != '' // empty namespace prefix is allowed
	xml_name = qualified_name(if has_ns { ns_prefix } else { parent_prefix }, xml_name)
	if has_ns {
		ns_uri_attr_prefix := if ns_prefix != '' { ':' + ns_prefix } else { '' }
		xml_attrs << 'xmlns' + ns_uri_attr_prefix + "='" + xml.escape_text(ns_uri) + "'"
	}

	// Traverse over struct fields to collect their options and XML attributes.
	mut fields := []FieldInfo{}
	mut has_content := false
	mut has_text := false
	$for field in T.fields {
		mut info := FieldInfo{}
		$for attr in field.attributes {
			$if attr is Name {
				info.name = attr.name
			} $else $if attr is Attr {
				info.kind = .attr
			} $else $if attr is Text {
				info.kind = .text
			} $else $if attr is CDATA {
				info.kind = .cdata
			} $else $if attr is Comment {
				info.kind = .comment
			} $else {
				if attr.name == 'skip' {
					info.skip = true
				} else if attr.name == 'omitempty' {
					info.omitempty = true
				}
			}
		}
		if info.name == '-' {
			info.skip = true
		} else if info.name == '' {
			info.name = rename_field(field.name, rename_how)
		}
		if !info.skip {
			value := val.$(field.name)
			info.skip = is_none(value) || (info.omitempty && is_empty(value))
			if !info.skip {
				if info.kind == .attr {
					xml_attrs << info.name + "='" + xml.escape_text(value_text(value)) + "'"
				} else {
					has_content = true
					has_text = has_text || info.kind in [.text, .cdata]
				}
			}
		}
		fields << info
	}
	// Start building XML node.
	e.builder.write_string(line_prefix + '<' + xml_name)
	if xml_attrs.len > 0 {
		e.builder.write_string(' ' + xml_attrs.join(' '))
	}
	// We must close XML node with `/>` if struct has no fields, or all its fields
	// are left out or written as XML attributes.
	if !has_content {
		e.builder.write_string('/>')
		return
	}
	e.builder.write_string('>')
	outer_inline := e.inline
	e.inline = outer_inline || has_text
	e.end_line()
	e.level++
	mut idx := 0
	$for field in T.fields {
		info := fields[idx]
		idx++
		if !info.skip {
			value := val.$(field.name)
			match info.kind {
				.attr {}
				.text {
					e.builder.write_string(xml.escape_text(value_text(value)))
				}
				.cdata {
					e.builder.write_string('<![CDATA[' + value_text(value) + ']]>')
				}
				.comment {
					e.builder.write_string(e.make_prefix() + '<!-- ' +
						xml.escape_text(value_text(value)) + ' -->')
					e.end_line()
				}
				.element {
					e.encode_value(value, info.name, if has_ns { ns_prefix } else { '' })
				}
			}
		}
	}
	e.level--
	e.builder.write_string(e.make_prefix() + closetag(xml_name))
	e.inline = outer_inline
}

// end_line ends the current line in prettify print mode.
fn (mut e Encoder) end_line() {
	if e.prettify && !e.inline {
		e.builder.write_string('\n')
	}
}

fn (e Encoder) make_prefix() string {
	if e.prettify && !e.inline {
		return e.prefix + e.indent.repeat(e.level)
	}
	return ''
}

fn qualified_name(prefix string, name string) string {
	return if prefix == '' { name } else { prefix + ':' + name }
}

fn opentag(t string) string {
	return '<' + t + '>'
}

fn closetag(t string) string {
	return '</' + t + '>'
}

// FieldKind is the kind of XML node a struct field is written as.
enum FieldKind {
	element
	attr
	text
	cdata
	comment
}

// FieldInfo describes how a struct field is written.
struct FieldInfo {
mut:
	name      string
	kind      FieldKind
	skip      bool
	omitempty bool
}

fn unwrap_option[T](val ?T) T {
	return val or { $zero(T) }
}

fn is_none[T](val T) bool {
	$if T is $option {
		return val == none
	} $else {
		return false
	}
}

// value_text returns the unescaped text of a value, options are unwrapped.
fn value_text[T](val T) string {
	$if T is $option {
		if val == none {
			return ''
		}
		return value_text(unwrap_option(val))
	} $else {
		return val.str()
	}
}

// is_empty reports whether `@[omitempty]` leaves the value out.
fn is_empty[T](val T) bool {
	$if T is $option {
		if val == none {
			return true
		}
		return is_empty(unwrap_option(val))
	} $else $if T.indirections != 0 {
		return val == unsafe { nil }
	} $else $if T.unaliased_typ is string {
		return val == ''
	} $else $if T.unaliased_typ is bool {
		return !bool(val)
	} $else $if T.unaliased_typ is $int || T.unaliased_typ is $float {
		return val == 0
	} $else $if T.unaliased_typ is $array || T.unaliased_typ is $map {
		return val.len == 0
	} $else $if T.unaliased_typ is $enum {
		return val == unsafe { T(0) }
	} $else $if T.unaliased_typ is $struct {
		return val == $zero(T)
	} $else {
		return false
	}
}

// rename_field converts a snake_case field name for the `RenameAll` attribute.
fn rename_field(name string, how string) string {
	return match how {
		'camelCase' { camel_case(name, false) }
		'PascalCase' { camel_case(name, true) }
		else { name }
	}
}

fn camel_case(name string, upper_first bool) string {
	mut out := []u8{cap: name.len}
	mut upper := upper_first
	for c in name {
		if c == `_` {
			upper = upper_first || out.len > 0
			continue
		}
		out << if upper && c >= `a` && c <= `z` { c - 32 } else { c }
		upper = false
	}
	return out.bytestr()
}
