extends VBoxContainer


func _ready() -> void:
	connect_signals()
	
	
func connect_signals() -> void:
	var _1: int = Marketplace.buy_from_listing_complete.connect(_on_buy_from_listing_complete)
	
	
func buy_data(listing_id: String, quantity: String, asset_name: String, price: String, currency: String, currency_contract_address: String) -> void:
	if %BuyButton.pressed.is_connected(_on_buy_button_pressed):
		return
	%BuyButton.pressed.connect(_on_buy_button_pressed.bind(listing_id, quantity, price, currency_contract_address))
	%Balance.text = "Balance " + currency
	%Name.text = asset_name
	%PricePerToken.text = price + " " + currency
	
	
func _on_buy_from_listing_complete(message: Dictionary) -> void:
	Marketplace.get_valid_farm_plots()
	if message.has("error"):
		for node: Control in get_tree().get_nodes_in_group(&"MainMenu"):
			node.message_box("Error encountered. Please try again")
		return
		
	for node: Control in get_tree().get_nodes_in_group(&"MainMenu"):
		node.message_box("Purchase complete")
	%BuyButton.disabled = false
	
	
func _on_buy_button_pressed(listing_id: String, quantity: String, price: String, currency_contract_address: String) -> void:
	buy_based_on_login_type(listing_id, quantity, price, currency_contract_address)
	%BuyButton.disabled = true
	for node: Control in get_tree().get_nodes_in_group(&"MainMenu"):
		node.message_box("Purchase is in progress...")
	get_parent().visible = false
	visible = false
	
	
func buy_based_on_login_type(listing_id: String, quantity: String, price: String, currency_contract_address: String) -> void:
	
	print(User.login_type)
	match User.login_type:
		"dev_bypass":
			Marketplace.buy_from_listing(listing_id, quantity)
		"wallet":
			# Example: fill params properly
			var contract_address: String = Marketplace.MARKETPLACE_CONTRACT
			var buy_for: String = User.wallet_address     # the current wallet user
			var expected_total_price: String = str(int(quantity) * int(price)) # simple example
			var value_wei: String = expected_total_price  # if paying in ETH/native
			WalletAppkit.buy_from_listing(
				contract_address,
				listing_id,
				buy_for,
				quantity,
				currency_contract_address,
				expected_total_price,
				value_wei
			)
		"google":
			pass
	
