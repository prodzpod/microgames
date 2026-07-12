class_name IntegrationHelper extends Node
## Does whatever twitcher does but in a manner that is less badshape[br]
## To activate, create a "InteractionHelper" node from the dropdown.[br]
## DO NOT add additional TwitchService or remove this node from the scene!

func _enter_tree() -> void:
	instance = self
	#add_child(preload("res://addons/twitcher/twitch_service.tscn").instantiate())

static var instance: IntegrationHelper
## Prints integration helper related stuff to log.
@export var DEBUG := false
## Chat color to show for [method IntegrationHelper.format_chat]
@export var default_chat_color := "#FFFFFF"
## scopes for Twitcher.
#@export var scopes: OAuthScopes = preload("res://addons/twitcher/auth/preset_overlay_scopes.tres")
## your 7tv URL, should look like [code]https://7tv.app/users/01HW73CRB00006SC0XBSKSF2S3[/code]
@export var _7tv_url: String = ""
var _is_ready = false
signal _became_ready
static var _7TV_EMOTES := []
var _busy = false
signal _stopped_being_busy
func _ready() -> void:
	#TwitchMediaLoader.instance.image_transformer = NativeImageTransformer.new()
	#_added_listeners = []
	#_log(["Integration Starting"])
	#await TwitchService.instance.setup()
	#var me = await TwitchService.instance.get_current_user()
	_is_ready = true
	_became_ready.emit()
	#if _7tv_url != "":
		#_log(["Connecting to 7TV..."])
		#DirAccess.make_dir_absolute(_cache_7tv)
		#var arr = _7tv_url.split("/")
		#if await IntegrationHelper.http_request("https://7tv.io/v3/users/" + arr[len(arr) - 1]) == OK:
			#var connections: Array = IntegrationHelper.result.connections
			#var _idx = connections.find_custom(func(x): return x.platform == "TWITCH" && x.username == me.login);
			#if _idx == -1: _log(["7TV Connection failed!"])
			#else: 
				#var files = DirAccess.get_files_at(_cache_7tv)
				#var emotes = connections[_idx].emote_set.emotes
				#for emote in emotes:
					#var animated = emote.data.host.files.any(func(x): return x.name.ends_with(".gif"))
					#_7TV_EMOTES.push_back({
						#"id": emote.id,
						#"regex": RegEx.create_from_string("\\b%s\\b" % emote.name),
						#"animated": animated,
						#"big": "https://cdn.7tv.app/emote/%s/3x.%s" % [emote.id, "gif" if animated else "png"],
						#"small": "https://cdn.7tv.app/emote/%s/1x.%s" % [emote.id, "gif" if animated else "png"],
						#"cache": ResourceLoader.load(_cache_7tv.path_join(emote.id + ".res")) if emote.id + ".res" in files else null
					#})
				#_log(["%s Emotes Loaded!" % len(_7TV_EMOTES)])
	#_log(["Connected to: ", me.display_name])

#region eventsub
#static var _added_listeners: Array[TwitchEventsubDefinition] = []

## Subscribe to an EventSub thing.[br]
## check [url]https://dev.twitch.tv/docs/eventsub/eventsub-subscription-types/[/url][br][br]
## [param event]: what is in the "Name" field of twitch API docs, such as [code]channel.channel_points_custom_reward_redemption.add[/code].[br]
## [param condition]: what is in the "Condition" field of twitch API docs in JSON format.[br]
## [param fn]: [Callable] or [Signal] to call when a message is recieved. parameter is a single [Dictionary] data of the respective "Payload".
#static func subscribe_eventsub(event: String, condition: Dictionary, fn):
	#if not instance._is_ready: 
		#_log(["Waiting for ready"])
		#await instance._became_ready
	#_log(["Subscribing to: ", event, " (", condition, ")"])
	#var defs = TwitchEventsubDefinition.ALL.values()
	#var idx = defs.find_custom(func(x: TwitchEventsubDefinition): return x.value == event)
	#if idx == -1:
		#_log(["Invalid Eventsub Name!"])
		#return
	#await TwitchService.instance.subscribe_event(defs[idx], condition)
	#if event not in _added_listeners:
		#var listener := TwitchEventListener.new()
		#listener.subscription_definition = defs[idx]
		#listener.eventsub = TwitchEventsub.instance
		#listener.received.connect(_eventsub_message.bind(fn))
		#instance.add_child(listener)
		#_log(["Listener Added for ", event])
#
#static func _eventsub_message(data, fn):
	#_log(["Data Recieved: ", data])
	#if fn != null: 
		#if fn is Signal: fn.emit(data)
		#else: fn.call(data)
#endregion

#region helix
## Actual result of the [method IntegrationHelper.api_request] or [method IntegrationHelper.http_request].[br]
## only updated if the request succeeded and returned [constant Error.OK].
static var result = null

## Sends an API request to twitch.[br]
## see [url]https://dev.twitch.tv/docs/api/reference/[/url] for reference.
## [br][br]
## [param url]: what is in the "URL" field of twitch API docs, such as [code]PUT https://api.twitch.tv/helix/users[/code].[br]
## [param params]: what is in the "Request Query Parameters" field of twitch API docs in JSON format.[br]
## [param body]: what is in the "Request Body" field of twitch API docs in JSON format.[br]
## Returns [constant Error.OK] if succeeded and populates the result as [Array] or [Dictionary] in [member IntegrationHelper.result].
#static func api_request(url: String, params = {}, body = null) -> Error:
	#var res = await api_request_raw(url, params, body)
	#if res == OK: result = _parse(result.get_string_from_utf8())
	#return res
	#
### Sends an API request to twitch.[br]
### see [url]https://dev.twitch.tv/docs/api/reference/[/url] for reference.
### [br][br]
### [param url]: what is in the "URL" field of twitch API docs, such as [code]PUT https://api.twitch.tv/helix/users[/code].[br]
### [param params]: what is in the "Request Query Parameters" field of twitch API docs in JSON format.[br]
### [param body]: what is in the "Request Body" field of twitch API docs in JSON format.[br]
### Returns [constant Error.OK] if succeeded and populates the result as raw [PackedByteArray] in [member IntegrationHelper.result].
#static func api_request_raw(url: String, params = {}, body = null) -> Error:
	#if not instance._is_ready: 
		#_log(["Waiting for ready"])
		#await instance._became_ready
	#if instance._busy: 
		#_log(["Waiting for busy"])
		#await instance._stopped_being_busy
	#instance._busy = true
	#var g = _get_method_and_path(url, params)
	#_log(["API Requested: ", g[0], " ", g[1]])
	#var res := await TwitchService.instance.api.request(g[1].substr(len("https://api.twitch.tv/helix")), g[0], body, "application/json" if body != null else "")
	#var ok = 200 <= res.response_code and res.response_code < 300
	#_log(["Data Recieved: ", res.response_code, " ", res.response_data.get_string_from_utf8().substr(0, 100)])
	#if ok: result = res.response_data
	#instance._busy = false
	#instance._stopped_being_busy.emit()
	#return OK if ok else ERR_BUG
#endregion

#region raw http
## Sends an HTTP request to the internet.[br][br]
## [param url]: method and URL to fetch, formatted like [code]PUT https://api.twitch.tv/helix/users[/code] to parity with twitch API.[br]
## [param params]: query parameters in JSON format.[br]
## [param body]: request body in JSON format.[br]
## Returns [constant Error.OK] if succeeded and populates the result as [Array] or [Dictionary] in [member IntegrationHelper.result].
static func http_request(url: String, params = {}, body = "") -> Error:
	var res = await http_request_raw(url, params, body)
	if res == OK: result = _parse(result.get_string_from_utf8())
	return res
	
## Sends an HTTP request to the internet.[br][br]
## [param url]: method and URL to fetch, formatted like [code]PUT https://api.twitch.tv/helix/users[/code] to parity with twitch API.[br]
## [param params]: query parameters in JSON format.[br]
## [param body]: request body in JSON format.[br]
## Returns [constant Error.OK] if succeeded and populates the result as raw [PackedByteArray] in [member IntegrationHelper.result].
static func http_request_raw(url: String, params = {}, body = "") -> Error:
	if not instance._is_ready: 
		_log(["Waiting for ready"])
		await instance._became_ready
	if instance._busy: 
		_log(["Waiting for busy"])
		await instance._stopped_being_busy
	instance._busy = true
	var g = _get_method_and_path(url, params)
	body = JSON.stringify(body) if body is Dictionary else body
	_log(["HTTP Requested: ", g[0], " ", g[1], " ", body])
	var req = HTTPRequest.new()
	req.request_completed.connect(_on_http)
	instance.add_child(req)
	req.request(g[1], ["content-type: application/json"], g[0], body)
	await instance._http_done
	req.queue_free()
	_log(["Data Recieved: ", _http_code, " ", _http_body.get_string_from_utf8().substr(0, 100)])
	var ret = ERR_BUG if 200 < _http_code and _http_code <= 300 else OK
	result = _http_body
	instance._busy = false
	instance._stopped_being_busy.emit()
	return ret

signal _http_done
static var _http_code: int = 0
static var _http_body: PackedByteArray
static func _on_http(result: HTTPRequest.Result, response_code: int, headers: PackedStringArray, body: PackedByteArray):
	_http_code = response_code
	_http_body = body
	instance._http_done.emit()

static var _bytes_to_images = {}
## Turns [PackedByteArray] into [ImageTexture] to be used in sprites. Use in tandem with [method IntegrationHelper.http_request_raw].[br][br]
## [param bytes]: the returned body from the http request.
## [param mode]: the image file extension. can be [code]png[/code], [code]jpg[/code], [code]webp[/code] or [code]svg[/code]. GIF files require a different godot extension.
## Returns the [ImageTexture] object, and caches the result.
static func bytes_to_image(bytes: PackedByteArray, mode: String = "png") -> ImageTexture:
	var _hash = hash(bytes)
	if hash in _bytes_to_images: return _bytes_to_images[_hash]
	var image = Image.new()
	match mode:
		"png": image.load_png_from_buffer(bytes)
		"jpg": image.load_jpg_from_buffer(bytes)
		"webp": image.load_webp_from_buffer(bytes)
		"svg": image.load_svg_from_buffer(bytes)
	var ret = ImageTexture.create_from_image(image)
	_bytes_to_images[_hash] = ret
	return ret
#endregion

#region websocket
static var _added_websockets := {}

## Opens a WebSocket connection.[br][br]
## [param url]: URL to connect to, formatted like [code]wss://heat.prod.kr/prodzpod[/code].[br]
## [param fn]: [Callable] or [Signal] to call when a message is recieved. parameter is a single [String] message.
## Returns a [WebsocketClient] you can [method WebsocketClient.send_text] to. you can also get it again by calling this method to the same URL again.
static func connect_websocket(url: String, fn = null) -> WebsocketClient:
	if not instance._is_ready: 
		_log(["Waiting for ready"])
		await instance._became_ready
	if url in _added_websockets.keys(): return _added_websockets[url]
	var ws = WebsocketClient.new()
	ws.auto_reconnect = true
	ws.connection_url = url
	ws.connection_established.connect(_websocket_ready.bind(url, ws))
	ws.connection_closed.connect(_websocket_close.bind(url, ws))
	ws.message_received.connect(_websocket_message.bind(fn, url, ws))
	instance.add_child(ws)
	_added_websockets[url] = ws
	return ws

static func _websocket_ready(url: String, ws: WebsocketClient):
	_log(["WebSocket Connected: ", url])
static func _websocket_close(url: String, ws: WebsocketClient):
	_log(["WebSocket Disconnected: ", url, ", Reconnecting..."])
static func _websocket_message(message: PackedByteArray, fn, url: String, ws: WebsocketClient):
	var text = message.get_string_from_utf8()
	_log(["WebSocket ", url, " message recieved: ", text])
	if fn != null: 
		if fn is Signal: fn.emit(text)
		else: fn.call(text)
#endregion

static func _get_method_and_path(url: String, params: Dictionary) -> Array:
	var parts = url.split(" ", true, 1)
	var method: int = HTTPClient.METHOD_GET
	var path: String = parts[1] if len(parts) > 1 else parts[0]
	if len(parts) > 1: match (parts[0] as String).strip_edges().to_upper():
		"CONNECT": method = HTTPClient.METHOD_CONNECT
		"DELETE": method = HTTPClient.METHOD_DELETE
		"GET": method = HTTPClient.METHOD_GET
		"HEAD": method = HTTPClient.METHOD_HEAD
		"OPTIONS": method = HTTPClient.METHOD_OPTIONS
		"PATCH": method = HTTPClient.METHOD_PATCH
		"POST": method = HTTPClient.METHOD_POST
		"PUT": method = HTTPClient.METHOD_PUT
		"TRACE": method = HTTPClient.METHOD_TRACE
	if "?" not in path: path += "?"
	path += "&".join(params.keys().map(func(x): return "%s=%s" % [x.uri_encode(), str(params[x]).uri_encode()]))
	return [method, path]

static func _parse(data: String):
	data = data.strip_edges()
	if data.begins_with("[") or data.begins_with("{"): return JSON.parse_string(data)
	match data.to_lower():
		"": return null
		"null": return null
		"true": return true
		"false": return false
	return data

#region obs
## OBS Websocket port. check OBS > Tools > WebSocket Server Settings.
@export var OBS_WEBSOCKET_PORT = 4455
static var _obs = null
static func _connect_obs():
	if not instance._is_ready: await instance._became_ready
	if _obs != null: (_obs as WebsocketClient).close()
	_obs = await connect_websocket("ws://localhost:" + str(instance.OBS_WEBSOCKET_PORT), _on_obs)
	await instance._on_obs_connected

## Requests and recieves data from OBS Websocket. For how to make OBS requests, see [url]https://github.com/obsproject/obs-websocket/blob/master/docs/generated/protocol.md#requests[/url].[br][br]
## [param type]: The type of request to send, the title of each request section.[br]
## [param data]: The [code]Request Fields[/code] mentioned under each section.[br] 
## Returns a [Dictionary] with [code]Response Fields[/code] if applicable.
static func obs_request(type: String, data: Dictionary = {}):
	if _obs == null: await _connect_obs()
	var id = "%s-%s-%s-%s-%s" % [_random_hex(8), _random_hex(4), _random_hex(4), _random_hex(4), _random_hex(12)]
	(_obs as WebsocketClient).send_text(JSON.stringify({
		"op": 6,
		"d": {
			"requestType": type,
			"requestId": id,
			"requestData": data
		}
	}))
	while true:
		await instance._on_obs_recieved
		if _obs_current_data.requestId == id:
			if _obs_current_data.requestStatus.code != 100: printerr("[Integration Helper: OBS]", _obs_current_data.requestStatus)
			return _obs_current_data.responseData.duplicate(true) if ("responseData" in _obs_current_data) else null

static var _obs_current_data: Dictionary
signal _on_obs_connected
signal _on_obs_recieved
static func _on_obs(_data: String):
	var data = JSON.parse_string(_data)
	if data.op == 0: (_obs as WebsocketClient).send_text(JSON.stringify({ "op": 1, "d": { "rpcVersion": 1 }}))
	if data.op == 2: instance._on_obs_connected.emit()
	if data.op != 7: return
	_obs_current_data = data.d
	instance._on_obs_recieved.emit()
#endregion

static func _random_hex(number: int) -> String:
	var res = ""
	for __ in number: res += "1234567890abcdef"[randi_range(0, 15)]
	return res

#somewhat deeply mangled version of the twitcher example
#region chat
### Formats a chat returned by [code]channel.chat.message[/code] eventsub.[br][br]
### [param data]: The [Dictionary] that the eventsub returned.[br]
### [param format]: the format of the chat.[br][br]
### {badge}: the badge icons.[br]
### {name}: username of the chatter.[br]
### {h}, {m}, {s}: the timestamp of the chat.[br]
### {color}: the twitch color of the chatter.[br]
### {text}: the chat itself.[br]
### Returns a BBCode-formatted text to be rendered or compared against. If you plan to render it, you MUST do it via [method IntegrationHelper.render_chat].
#static func format_chat(data: Dictionary, format: String = "{text}") -> String:
	#var chat = TwitchChatMessage.from_json(data)
	#var time_data: Dictionary = Time.get_time_dict_from_system()
	#return format \
		#.replace("{badge}", await _get_badges(chat)) \
		#.replace("{color}", chat.get_color(instance.default_chat_color)) \
		#.replace("{id}", chat.chatter_user_id) \
		#.replace("{login}", chat.chatter_user_login) \
		#.replace("{name}", chat.chatter_user_name) \
		#.replace("{h}", "%02d" % time_data["hour"]) \
		#.replace("{m}", "%02d" % time_data["minute"]) \
		#.replace("{s}", "%02d" % time_data["second"]) \
		#.replace("{text}", await _get_text(chat))
#static func _get_badges(chat: TwitchChatMessage) -> String:
	#var badges_dict: Dictionary = await chat.get_badges(TwitchMediaLoader.instance)
	#var badges: Array[SpriteFrames] = []
	#badges.assign(badges_dict.values())
	#var result_message: String = ""
	#var badge_id: int = 0
	#for badge: SpriteFrames in badges:
		#result_message += "[sprite id='b-%s']%s[/sprite]" % [badge_id, badge.resource_path]
		#badge_id += 1
	#return result_message
#static func _get_text(chat: TwitchChatMessage) -> String:
	#await chat.load_emotes_from_fragment(TwitchMediaLoader.instance)
	#var fragment_id: int = 0
	#var _7tv_id: int = 1000
	#var current_text: String = ""
	#for fragment: TwitchChatMessage.Fragment in chat.message.fragments:
		#fragment_id += 1
		#match fragment.type:
			#TwitchChatMessage.FragmentType.text:
				#for emote: Dictionary in _7TV_EMOTES: if emote.regex.search(fragment.text) != null:
					#var sprite: SpriteFrames = await _get_7tv_emote(emote)
					#while emote.regex.search(fragment.text) != null:
						#fragment.text = emote.regex.sub(fragment.text, "[sprite id='f-%s']%s[/sprite]" % [_7tv_id, sprite.resource_path], false)
						#_7tv_id += 1
				#current_text += fragment.text
			#TwitchChatMessage.FragmentType.cheermote:
				#var cheermote: SpriteFrames = await fragment.cheermote.get_sprite_frames(TwitchMediaLoader.instance, TwitchCheermoteDefinition.SCALE_1)
				#current_text += "[sprite id='f-%s']%s[/sprite]" % [fragment_id, cheermote.resource_path]
			#TwitchChatMessage.FragmentType.emote:
				#var emote: SpriteFrames = await fragment.emote.get_sprite_frames(TwitchMediaLoader.instance, 1)
				#current_text += "[sprite id='f-%s']%s[/sprite]" % [fragment_id, emote.resource_path]
			#TwitchChatMessage.FragmentType.mention:
				#current_text += "@%s" % fragment.mention.user_name
	#return current_text
#
### Renders the chat into a [RichTextLabel]. using this method is necessary to properly display emotes and badges.[br][br]
### [param node]: The node to render the chat message to.[br]
### [param chat]: the result of [method IntegrationHelper.format_chat].
#static func render_chat(node: RichTextLabel, chat: String) -> RichTextLabel:
	#_log(["Chat render attempted: ", node, " -> ", chat])
	#node.bbcode_enabled = true
	#node.fit_content = true
	#node.custom_effects = []
	#var sprite_effect : SpriteFrameEffect = SpriteFrameEffect.new()
	#node.install_effect(sprite_effect)
	#node.text = sprite_effect.prepare_message(chat, node)
	#return node
#
#static var _cache_7tv = "user://7tv_emotes"
#static func _get_7tv_emote(emote) -> SpriteFrames:
	#if emote.cache != null: return emote.cache
	#var _name = _cache_7tv.path_join("%s" % emote.id) + ".res"
	#if await http_request_raw(emote.small) == OK:
		#var res: SpriteFrames
		#if result[0] == 71 and result[1] == 73 and result[2] == 70: # GIF
			#res = TwitchMediaLoader.instance.image_transformer.convert_image(_name, result, _name)
		#else: res = TwitchMediaLoader.instance.static_image_transformer.convert_image(_name, result, _name)
		#ResourceSaver.save(res, _name, ResourceSaver.SaverFlags.FLAG_CHANGE_PATH | ResourceSaver.SaverFlags.FLAG_COMPRESS)
		#emote.cache = res
		#return res
	#return null
#endregion

static func _log(a): if instance.DEBUG: 
	var b = ["[Interaction Helper]"]
	b.append_array(a)
	print.callv(b)
