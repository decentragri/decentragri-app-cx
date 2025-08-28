
extends Node


signal on_wallet_connected(wallet_address: String)
signal on_wallet_connected_failed(message: String)
signal on_wallet_disconnected(message: String)

signal on_signature_success(signature: String, wallet_address: String)
signal on_signature_failed(message: String)

signal on_buy_listing_success
signal on_buy_listing_failed


var android_plugin: Object

func _ready() -> void:
	var plugin_name: String = "WalletAppKit"
	if not android_plugin:
		if Engine.has_singleton(plugin_name):
			print("WalletAppKit plugin found!")
			android_plugin = Engine.get_singleton(plugin_name)
			connect_signals()
		else:
			printerr("No WalletAppKit plugin found!")
	
	
func connect_signals() -> void:
	android_plugin.on_wallet_connected.connect(_on_wallet_connected)
	android_plugin.on_wallet_disconnected.connect(_on_wallet_disconnected)
	android_plugin.on_wallet_connect_failed.connect(_on_wallet_connect_failed)
	
	android_plugin.on_wallet_signature_success.connect(_on_wallet_signature_success)
	android_plugin.on_wallet_signature_failed.connect(_on_wallet_signature_failed)
	
	android_plugin.on_buy_listing_success.connect(_on_buy_listing_success)
	android_plugin.on_buy_listing_failed.connec(_on_buy_listing_failed)
	
	
func connect_wallet(wallet_name: String, chain_id: int) -> void:
	if OS.get_name() == "Android":
		android_plugin.connectWallet(wallet_name, chain_id)
		
		
func disconnect_wallet() -> void:
	if OS.get_name() == "Android":
		android_plugin.disconnectWallet()
		

func check_existing_session() -> void:
	if OS.get_name() == "Android":
		android_plugin.checkExistingSession()
		

func sign_nonce(nonce: String) -> void:
	if OS.get_name() == "Android":
		android_plugin.signNonce()
	
	
func _on_wallet_connected(message: String) -> void:
	on_wallet_connected.emit(message)
		

func _on_wallet_disconnected(message: String) -> void:
	on_wallet_disconnected.emit(message)
		


func _on_wallet_connect_failed(message: String) -> void:
	on_wallet_connected_failed.emit(message)


func _on_wallet_signature_success(signature: String, wallet_address: String) -> void:
	on_signature_success.emit(signature, wallet_address)
	
	
func _on_wallet_signature_failed(message: String) -> void:
	on_signature_success.emit(message)



func buy_from_listing(contract_address: String, listing_id: String, buy_for: String, quantity: String, currency: String, expected_total_price: String, value_wei: String) -> void:
	if android_plugin:
		android_plugin.buyFromListing(contract_address, listing_id, buy_for, quantity, currency, expected_total_price, value_wei)


func _on_buy_listing_success(message: String) -> void:
	on_buy_listing_success.emit(message)
	
func _on_buy_listing_failed(message: String) -> void:
	on_signature_success.emit(message)
	
