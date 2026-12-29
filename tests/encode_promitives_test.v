import xmlencoder

fn test_encode_string() {
	assert xmlencoder.encode('str') == '<string>str</string>'
}

fn test_encode_numbers() {
	assert xmlencoder.encode(1) == '<int>1</int>'
	assert xmlencoder.encode(i8(1)) == '<i8>1</i8>'
	assert xmlencoder.encode(i16(1)) == '<i16>1</i16>'
	assert xmlencoder.encode(i32(1)) == '<i32>1</i32>'
	assert xmlencoder.encode(i64(1)) == '<i64>1</i64>'
	assert xmlencoder.encode(u8(1)) == '<u8>1</u8>'
	assert xmlencoder.encode(u16(1)) == '<u16>1</u16>'
	assert xmlencoder.encode(u32(1)) == '<u32>1</u32>'
	assert xmlencoder.encode(u64(1)) == '<u64>1</u64>'
	assert xmlencoder.encode(f32(1.1)) == '<f32>1.1</f32>'
	assert xmlencoder.encode(f64(1.1)) == '<f64>1.1</f64>'
	assert xmlencoder.encode(int(1)) == '<int>1</int>'
	assert xmlencoder.encode(uint(1)) == '<uint>1</uint>'
}

fn test_encode_arrays() {
	assert xmlencoder.encode([1, 2, 3]) == '<int>1</int><int>2</int><int>3</int>'
}
