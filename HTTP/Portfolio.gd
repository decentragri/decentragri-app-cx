extends Node


var GetPorfolioSummary: HTTPRequest
var wrGetPorfolioSummary: WeakRef
signal get_portfolio_complete(porfolio: Dictionary)


func get_portfolio_summary() -> void:
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	GetPorfolioSummary = prepared_http_req.request
	wrGetPorfolioSummary= prepared_http_req.weakref

	var _connect: int = GetPorfolioSummary.request_completed.connect(_on_get_portfolio_summary_completed)
	Utils.logger.info("Call to get portfolio summary")
	
	var request_url: String = Utils.host + "/api/portfolio/summary"
	Utils.send_get_request(GetPorfolioSummary, request_url)


func _on_get_portfolio_summary_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	# Check the HTTP response status.
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	
	# Check if the server update was successful.
	if status_check:
		var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
		if json_body != null:
			
			if json_body.has("error"):
				get_portfolio_complete.emit({ "error": json_body.error })
			else:
				get_portfolio_complete.emit(json_body)
		else:

			get_portfolio_complete.emit({ "error": "Unknown server error" })
	else:
		var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
		print("burat:", json_body)
		get_portfolio_complete.emit({ "error": "Unknown server error" })
