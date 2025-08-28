extends Control



func slot_data(sale_data: Dictionary) -> void:
	var image_bytes: PackedByteArray = sale_data["imageBytes"]
	load_image(image_bytes)

	var attributes: Dictionary = sale_data["asset"]["attributes"][0]

	%Name.text = attributes["farmName"]
	%CropType.text = attributes["cropType"]
	%Owner.text = attributes["owner"]
	
	var price: String =  Utils.parse_big_int(str(sale_data["pricePerToken"]))
	%PricePerToken.text = price + " " + sale_data["currencyValuePerToken"]["symbol"]
	%SharesAmount.text = str(sale_data["quantity"])

	
	var listing_id: String = sale_data["id"]
	var currency_contract_address: String = sale_data["currencyContractAddress"]

	%BuyButton.pressed.connect(
		_on_buy_button_pressed.bind(
			listing_id,  
			attributes["farmName"], 
			price, 
			sale_data["currencyValuePerToken"]["symbol"],
			currency_contract_address
		)
	)
	
func load_image(image_sale: PackedByteArray) -> void:
	var image: Image = Image.new()
	var error: Error = image.load_png_from_buffer(image_sale)
	if error != OK:
		return
	var sale_image: Texture2D = ImageTexture.create_from_image(image)
	%SaleImage.texture = sale_image
	var mater: ShaderMaterial = %SaleImage.material
	mater.set_shader_parameter("Texture", sale_image)
	

func _on_buy_button_pressed(listing_id: String, asset_name: String, price: String, currency: String, currency_contract_address: String) -> void:
	for modal: Variant in get_tree().get_nodes_in_group(&"ModalContainer"):
		if modal.name == "ConfirmBuyModal":
			modal.get_parent().visible = true
			modal.visible = true
			modal.buy_data(listing_id, "1", asset_name, price, currency, currency_contract_address)
