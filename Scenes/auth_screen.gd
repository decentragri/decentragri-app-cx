extends Control

@onready var login_panel: Control = %LoginPanel

var nonce_received: String




func _ready() -> void:
	connect_signals()
	# Start with the login panel hidden at the off-screen position
	login_panel.position = Vector2(0, 1322)
	
	
func connect_signals() -> void:
	var _1: int = WalletAppkit.on_wallet_connected.connect(_on_wallet_connected)
	#var _2: int = WalletAppkit.on_wallet_connected_failed.connect(change_to_auth_scene)
	
	var _3: int = Auth.get_nonce_completed.connect(_on_get_nonce_completed)
	var _4: int = WalletAppkit.on_signature_success.connect(_on_signature_success)
	var _5: int = WalletAppkit.on_signature_failed.connect(_on_signature_failed)
	var _6: int = Auth.authenticate_wallet_complete.connect(change_to_main_menu_scene)


func _on_okx_wallet_button_pressed() -> void:
	WalletAppkit.connect_wallet("okx", 1)
	
	
func _on_trust_wallet_button_pressed() -> void:
	WalletAppkit.connect_wallet("trustwallet", 1)
	
	
func _on_rainbow_button_pressed() -> void:
	WalletAppkit.connect_wallet("rainbow", 1)
	
	
func show_login_panel() -> void:
	var tween: Tween = create_tween()
	var _1: PropertyTweener = tween.tween_property(
		login_panel,
		"position",
		Vector2(0, 473), # Target visible position
		0.8              # Duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	
func _on_login_button_pressed() -> void:
	show_login_panel()
	
	
func _on_wallet_connected(wallet_address: String) -> void:
	Auth.get_nonce(wallet_address)
	
	
func _on_get_nonce_completed(nonce: String) -> void:
	WalletAppkit.sign_nonce(nonce)
	nonce_received = nonce
	
	
func _on_signature_success(wallet_address: String, signature: String) -> void:
	Auth.authenticate_wallet(wallet_address, nonce_received, signature)
	
	
func _on_signature_failed(_message: String) -> void:
	pass
	
	
func change_to_main_menu_scene(response: Dictionary) -> void:
	if not response.has("error"):
		var scene: PackedScene = ResourceLoader.load("res://Scenes/main_menu.tscn")
		var _1: int = get_tree().change_scene_to_packed(scene)
	else:
		pass


func _on_google_button_pressed() -> void:
	OAuth.sign_in_google()
