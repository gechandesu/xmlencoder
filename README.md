# XML Encoding Library for V

The `xmlencoder` module provides a way to marshal V structs into XML documents,
similar to what the `json` module does.

## Attributes

Use attributes to set XML element names and to control how fields are written:

| Attribute | Applies to | Effect |
| --- | --- | --- |
| `@[xmlencoder.Name: 'name']` | struct, field | sets the XML name |
| `@[xmlencoder.NS('prefix', 'uri')]` | struct | sets the XML namespace |
| `@[xmlencoder.RenameAll: 'camelCase']` | struct | renames all fields to `camelCase` or `PascalCase` |
| `@[xmlencoder.Attr]` | field | writes the field as an XML attribute |
| `@[xmlencoder.Text]` | field | writes the field as character data, not as an XML element |
| `@[xmlencoder.CDATA]` | field | writes the field as character data wrapped in `<![CDATA[ ... ]]>` |
| `@[xmlencoder.Comment]` | field | writes the field as an XML comment, the value must not contain `--` |
| `@[skip]`, `@[xmlencoder.Name: '-']` | field | leaves the field out |
| `@[omitempty]` | field | leaves the field out if its value is empty |

Attributes can be combined: `@[xmlencoder.Attr; xmlencoder.Name: 'id']`.

The `xmlencoder.*` attributes are declared as attribute schemas, so the compiler checks them.
You can alias the module for shorter attribute names:

```v
import xmlencoder as xml

@[xml.Name: 'user']
struct User {
    id int @[xml.Attr]
}

fn main() {
    println(xml.encode(User{1}))
}
```
Result:
```
<user id='1'/>
```

A name set on a field takes precedence over the name set on the struct used as the field type.

## Examples

```v
import xmlencoder

@[xmlencoder.Name: 'user']
struct User {
    first_name      string @[xmlencoder.Name: 'firstName']
    last_name       string @[xmlencoder.Name: 'lastName']
    age             int
    email           string
    email_confirmed bool @[xmlencoder.Attr; xmlencoder.Name: 'emailConfirmed']
    skipped         int  @[xmlencoder.Name: '-']
    also_skipped    int  @[skip]
}

fn main() {
    user := User{
        first_name:      'John'
        last_name:       'Doe'
        age:             27
        email:           'johndoe@example.com'
        email_confirmed: true
    }
    encoded := xmlencoder.encode(user, prettify: true)
    println(encoded)
}
```
Result:
```
<user emailConfirmed='true'>
  <firstName>John</firstName>
  <lastName>Doe</lastName>
  <age>27</age>
  <email>johndoe@example.com</email>
</user>
```

**Attributes**:

```v
import xmlencoder

@[xmlencoder.Name: 'topology']
struct Topology {
    sockets int @[xmlencoder.Attr]
    cores   int @[xmlencoder.Attr]
    threads int @[xmlencoder.Attr]
}

fn main() {
    topo := Topology{1, 4, 1}
    println(xmlencoder.encode(topo))
}
```
Result:
```
<topology sockets='1' cores='4' threads='1'/>
```

**Text**:

```v
import xmlencoder

@[xmlencoder.Name: 'memory']
struct Memory {
    unit  string @[xmlencoder.Attr]
    value u64    @[xmlencoder.Text]
}

fn main() {
    mem := Memory{'MiB', 10240}
    println(xmlencoder.encode(mem))
}
```
Result:
```
<memory unit='MiB'>10240</memory>
```

With `prettify: true` no whitespace is added inside an element that has `Text` or `CDATA` fields,
since it would become a part of the data.

**CDATA**:

```v
import xmlencoder

struct Foo {
    cdata string @[xmlencoder.CDATA]
}

fn main() {
    foo := Foo{'R&D'} // `&` is not escaped inside CDATA
    println(xmlencoder.encode(foo))
}
```
Result:
```
<Foo><![CDATA[R&D]]></Foo>
```

**Comments**:

```v
import xmlencoder

struct Foo {
    comment string @[xmlencoder.Comment]
}

fn main() {
    foo := Foo{'Hello, World!'} // comment must not contain `--`!
    println(xmlencoder.encode(foo))
}
```
Result:
```
<Foo><!-- Hello, World! --></Foo>
```

**Renaming all fields**:

`RenameAll` accepts `camelCase` and `PascalCase`, any other value keeps the names as is.
It renames both elements and XML attributes, but not the struct itself or the fields of nested
structs. `Name` on a field takes precedence.

```v
import xmlencoder

@[xmlencoder.RenameAll: 'camelCase']
struct Account {
    account_id int @[xmlencoder.Attr]
    first_name string
    last_name  string @[xmlencoder.Name: 'surname']
}

fn main() {
    account := Account{1, 'John', 'Doe'}
    println(xmlencoder.encode(account, prettify: true))
}
```
Result:
```
<Account accountId='1'>
  <firstName>John</firstName>
  <surname>Doe</surname>
</Account>
```

**Options and empty values**:

A field that is `none` is left out. An Option that holds a value is written like a plain value,
even if it is zero or an empty string.

With `@[omitempty]` a field is also left out if it is zero, `false`, an empty string or array,
an enum value equal to 0, or a struct equal to its default value. This includes Options holding
such values.

```v
import xmlencoder

struct Item {
    title    ?string
    quantity ?int
    price    ?int   @[omitempty]
    note     string @[omitempty]
}

fn main() {
    item := Item{
        quantity: 0
        price:    0
    }
    println(xmlencoder.encode(item))
}
```
Result:
```
<Item><quantity>0</quantity></Item>
```

**XML Namespaces**:

`NS` takes the namespace prefix and URI. It is ignored if either of them is empty.
The URI is not validated.

```v
import xmlencoder

@[xmlencoder.Name: 'metadata']
@[xmlencoder.NS('examplens', 'https://example.com/xmlns/examplens')]
struct Metadata {
    tags []string @[xmlencoder.Name: 'tag']
}

fn main() {
    m := Metadata{['foo', 'bar', 'baz']}
    doc := xmlencoder.encode(m, prettify: true)
    println(doc)
}
```
Result:
```
<examplens:metadata xmlns:examplens='https://example.com/xmlns/examplens'>
  <examplens:tag>foo</examplens:tag>
  <examplens:tag>bar</examplens:tag>
  <examplens:tag>baz</examplens:tag>
</examplens:metadata>
```

If a field holds a struct with its own `NS`, the element uses the namespace of that struct.

For more examples see `examples/` and `tests/` directories.
