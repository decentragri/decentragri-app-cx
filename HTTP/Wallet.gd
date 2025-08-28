extends Node

# HTTP Request nodes for different wallet operations
var CreateWallet: HTTPRequest
var wrCreateWallet: WeakRef
var GetBalances: HTTPRequest
var wrGetBalances: WeakRef
var GetOwnedNFTs: HTTPRequest
var wrGetOwnedNFTs: WeakRef

# Signals for wallet operations
signal wallet_created(response: Dictionary)
signal balances_fetched(response: Dictionary)
signal nfts_fetched(response: Dictionary)

# JWT token (set this from your login/auth flow)
var jwt_token: String

# Create a new wallet using thirdweb's backend wallet API
func create_wallet() -> void:
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	CreateWallet = prepared_http_req.request
	wrCreateWallet = prepared_http_req.weakref
	
	var url: String = Utils.host + "/api/wallet/create"
	var _1: int = CreateWallet.request_completed.connect(_on_create_wallet_completed)
	Utils.send_post_request(CreateWallet, url, {})

func _on_create_wallet_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
	if status_check and json_body != null:
		wallet_created.emit(json_body)
	else:
		wallet_created.emit({"error": "Failed to create wallet"})
	if wrCreateWallet.get_ref():
		CreateWallet.queue_free()

# Get comprehensive balance information for a user
func get_user_balances() -> void:
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	GetBalances = prepared_http_req.request
	wrGetBalances = prepared_http_req.weakref
	
	var url: String = Utils.host + "/api/wallet/balances"
	var _1: int = GetBalances.request_completed.connect(_on_get_user_balances_completed)
	Utils.send_get_request(GetBalances, url)

func _on_get_user_balances_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
	if status_check and json_body != null:
		balances_fetched.emit(json_body)
	else:
		balances_fetched.emit({"error": "Failed to fetch user balances"})
	if wrGetBalances.get_ref():
		GetBalances.queue_free()

# Get owned NFTs from a specific contract
func get_owned_nfts(contract_address: String) -> void:
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	GetOwnedNFTs = prepared_http_req.request
	wrGetOwnedNFTs = prepared_http_req.weakref
	
	var url: String = Utils.host + "/api/wallet/nfts/%s" % contract_address
	Utils.logger.debug("Fetching NFTs from URL: " + url)
	var _1: int = GetOwnedNFTs.request_completed.connect(_on_get_owned_nfts_completed)
	Utils.send_get_request(GetOwnedNFTs, url)

func _on_get_owned_nfts_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
	if status_check and json_body != null:
		nfts_fetched.emit(json_body)
	else:
		nfts_fetched.emit({"error": "Failed to fetch owned NFTs"})
	if wrGetOwnedNFTs.get_ref():
		GetOwnedNFTs.queue_free()
