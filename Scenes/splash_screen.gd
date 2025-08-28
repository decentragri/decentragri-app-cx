extends Control


var nonce_received: String
var dev_mode: bool = true


func _ready() -> void:
	connect_signals()
	if OS.get_name() == "Android":
		DisplayServer.window_set_size(Vector2i(1080, 1920))
		
		# Add this dev mode check
	if dev_mode:
		print("🔧 Dev mode - attempting bypass...")
		_attempt_dev_bypass()
	else:
		WalletAppkit.check_existing_session()
	
	
	
func _attempt_dev_bypass() -> void:
	var http_request: HTTPRequest = HTTPRequest.new()
	add_child(http_request)
	
	var dev_token: String = "dev_bypass_7k9m2x8p4q1w6e3r5t7y9u0i2o4p6a8s1d3f5g7h9j2k4l6n8m0q2w4e6r8t0y2u4i6o8p0"
	var url: String = "http://127.0.0.1:9085/api/auth/dev-bypass"
	
	var headers: Array[String] = [
		"Content-Type: application/json",
		"X-Dev-Bypass-Token: " + dev_token
		]
	
	var _1: Error = http_request.request(url, headers, HTTPClient.METHOD_POST, "{}")
	var _2: int = http_request.request_completed.connect(_on_dev_bypass_complete)

func _on_dev_bypass_complete(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	
	print("ehh: ", response_code)
	if response_code == 200:
		var json: JSON = JSON.new()
		if json.parse(body.get_string_from_utf8()) == OK:
			print("✅ Dev bypass successful!")
			
			var response_data: Dictionary = json.data 
			
			# Extract and store tokens like normal authentication
			if response_data.has("tokens"):
				print(response_data)
				var tokens: Dictionary = response_data["tokens"]
				Auth.access_token = tokens.accessToken
				Auth.refresh_token = tokens.refreshToken
				User.username = response_data.tokens.userName
				User.login_type = response_data.loginType
				print("🔑 Dev tokens stored successfully")
			
			change_to_main_menu_scene(response_data)
		else:
			_fallback_to_wallet_auth()
	else:
		print(response_code)
		print("❌ Dev bypass failed, using wallet auth")
		_fallback_to_wallet_auth()



func _fallback_to_wallet_auth() -> void:
	WalletAppkit.check_existing_session()
	
func connect_signals() -> void:
	var _1: int = WalletAppkit.on_wallet_connected.connect(_on_wallet_connected)
	var _2: int = WalletAppkit.on_wallet_connected_failed.connect(change_to_auth_scene)
	
	var _3: int = Auth.get_nonce_completed.connect(_on_get_nonce_completed)
	var _4: int = WalletAppkit.on_signature_success.connect(_on_signature_success)
	var _5: int = WalletAppkit.on_signature_failed.connect(_on_signature_failed)
	var _6: int = Auth.authenticate_wallet_complete.connect(change_to_main_menu_scene)
	
	
func _on_wallet_connected(wallet_address: String) -> void:
	Auth.get_nonce(wallet_address)
	
	
func _on_get_nonce_completed(nonce: String) -> void:
	WalletAppkit.sign_nonce(nonce)
	nonce_received = nonce
	
	
func _on_signature_success(wallet_address: String, signature: String) -> void:
	Auth.authenticate_wallet(wallet_address, nonce_received, signature)
	
	
func _on_signature_failed(_message: String) -> void:
	pass
	
	
func change_to_auth_scene() -> void:
	var scene: PackedScene = ResourceLoader.load("res://Scenes/auth_screen.tscn")
	var _1: int = get_tree().change_scene_to_packed(scene)
	
	
func change_to_main_menu_scene(_response: Dictionary) -> void:
	var scene: PackedScene = ResourceLoader.load("res://Scenes/main_menu.tscn")
	var _1: int = get_tree().change_scene_to_packed(scene)
