extends Node

signal user_data_received(user_data: Dictionary)

var username: String
var wallet_address: String
var login_type: String


func _ready() -> void:
	var _1: int = Auth.session_check_complete.connect(_on_authentication_complete)
	var _2: int = Auth.login_complete.connect(_on_authentication_complete)
	var _3: int = Auth.authenticate_wallet_complete.connect(_on_authenticate_wallet_complete)
	
	
func _on_authentication_complete(user_data: Dictionary) -> void:
	if user_data.is_empty() or user_data.has("error"):
		return
	wallet_address = user_data.walletAddress
	username = _shorten_address(wallet_address)
	user_data_received.emit(user_data)

#type AuthenticateWalletResponse struct {
	#WalletAddress string                    `json:"walletAddress"`
	#Tokens        tokenServices.TokenScheme `json:"tokens"`
	#IsNewUser     bool                      `json:"isNewUser"`
	#Message       string                    `json:"message"`
#}
func _on_authenticate_wallet_complete(response: Dictionary) -> void:
	if response.has("error"):
		print(response.error)
		return
	var address: String = response.walletAddress
	wallet_address = address
	username = _shorten_address(address)
	
	login_type = response.loginType
	
	
# Shorten an Ethereum-style address like 0xabc123 -> 0x...123
func _shorten_address(addr: String) -> String:
	if addr.length() <= 6:
		return addr
	return addr.substr(0, 2) + "..." + addr.substr(addr.length() - 4, 4)
