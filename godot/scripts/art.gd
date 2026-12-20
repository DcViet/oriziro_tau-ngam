class_name Art
## Nạp hình theo tên. Hình của họa sĩ (res://art/<tên>.png) thắng hình tạm (res://art/tam/<tên>.png),
## nên thay hình không cần sửa code.

static var _cache := {}


static func tex(name: String) -> Texture2D:
	if _cache.has(name):
		return _cache[name]
	var t: Texture2D = null
	for p in ["res://art/%s.png" % name, "res://art/tam/%s.png" % name]:
		if ResourceLoader.exists(p):
			t = load(p)
			break
	_cache[name] = t
	return t
