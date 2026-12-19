extends RefCounted


static func local_addresses() -> Array[String]:
	var result: Array[String] = []
	for address_variant in IP.get_local_addresses():
		var address := str(address_variant)
		if address.contains(":") or address.begins_with("127.") or address.begins_with("169.254."):
			continue
		if not result.has(address):
			result.append(address)
	return result


static func browser_page_is_secure() -> bool:
	if not OS.has_feature("web") or not Engine.has_singleton("JavaScriptBridge"):
		return false
	var bridge = Engine.get_singleton("JavaScriptBridge")
	return str(bridge.eval("window.location.protocol", true)) == "https:"
