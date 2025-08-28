extends Node

var GetFeaturedProperty: HTTPRequest
var wrGetFeaturedProperty: WeakRef
signal get_featured_property_complete(porfolio: Dictionary)

var GetValidFarmPlots: HTTPRequest
var wrGetValidFarmPlots: WeakRef
signal get_valid_farm_plots_complete(farm_plots: Dictionary)

var BuyFromListing: HTTPRequest
var wrBuyFromListing: WeakRef
signal buy_from_listing_complete(farm_plots: Dictionary)

const MARKETPLACE_CONTRACT: String = "0x204239c1A74e6d1D17A6FE52172f3F8D26597DB9"


func get_featured_property() -> void:
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	GetFeaturedProperty = prepared_http_req.request
	wrGetFeaturedProperty = prepared_http_req.weakref

	var _connect: int = GetFeaturedProperty.request_completed.connect(_on_get_featured_property_completed)
	Utils.logger.info("Call to get featured property")
	
	var request_url: String = Utils.host + "/api/marketplace/featured-property"
	Utils.send_get_request(GetFeaturedProperty, request_url)
	
	
func get_valid_farm_plots() -> void:
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	GetValidFarmPlots = prepared_http_req.request
	wrGetValidFarmPlots = prepared_http_req.weakref

	var _connect: int = GetValidFarmPlots.request_completed.connect(_on_get_valid_farm_plots_completed)
	Utils.logger.info("Call to get valid farm plots")
	
	var request_url: String = Utils.host + "/api/marketplace/valid-farmplots"
	Utils.send_get_request(GetValidFarmPlots, request_url)
	
	
func _on_get_featured_property_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	# Check the HTTP response status.
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	
	# Check if the server update was successful.
	if status_check:
		var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
		if json_body != null:
			if json_body.has("error"):
				get_featured_property_complete.emit({ "error": json_body.error })
			else:
				get_featured_property_complete.emit(json_body)
		else:
			get_featured_property_complete.emit({ "error": "Unknown server error" })
	else:
		get_featured_property_complete.emit({ "error": "Unknown server error" })
	
	
func _on_get_valid_farm_plots_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	# Check the HTTP response status.
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	
	# Check if the server update was successful.
	if status_check:
		var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
		if json_body != null:
			if json_body.has("error"):
				get_valid_farm_plots_complete.emit({ "error": json_body.error })
			else:
				get_valid_farm_plots_complete.emit(json_body)
		else:
			get_valid_farm_plots_complete.emit({ "error": "Unknown server error" })
	else:
		get_valid_farm_plots_complete.emit({ "error": "Unknown server error" })


func buy_from_listing(listing_id: String, quantity: String) -> void:
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	BuyFromListing = prepared_http_req.request
	wrBuyFromListing = prepared_http_req.weakref
	
	var _connect: int = BuyFromListing.request_completed.connect(_on_get_nonce_completed)
	Utils.logger.info("Call to get buy from listing")
	
	var request_url: String = Utils.host + "/api/marketplace/buy-from-listing"
	var payload: Dictionary[String, String] = { "listingId": listing_id, "quantity": quantity }
	Utils.send_post_request(BuyFromListing, request_url, payload)
	
	
func _on_get_nonce_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	if status_check:
		var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
		if json_body != null:
			if json_body.has("error"):
				buy_from_listing_complete.emit({ "error": json_body.error })
			else:
				buy_from_listing_complete.emit(json_body)
		else:
			buy_from_listing_complete.emit({ "error": "Unknown server error" })
	else:
		buy_from_listing_complete.emit({ "error": "Unknown server error"})
