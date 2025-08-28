extends Node


const utils_static: Script = preload("res://HTTP/utils.gd")

var ValidateSession: HTTPRequest 
var wrValidateSession: WeakRef
signal session_check_complete(session: Dictionary[String, String])

signal login_complete(login_data: Dictionary)
signal logout_complete

var RenewToken: HTTPRequest
var wrRenewToken: WeakRef
signal token_renew_complete

var GetNonce: HTTPRequest
var wrGetNonce: WeakRef
signal get_nonce_completed(nonce: Dictionary)

var AuthenticateWallet: HTTPRequest
var wrAuthenticateWallet: WeakRef
signal authenticate_wallet_complete(response: Dictionary)


var AuthenticateGoogle: HTTPRequest
var wrAuthenticateGoogle: WeakRef
signal authenticate_google_complete(response: Dictionary)




var login_type: String
var last_login_type: String

var access_token: String
var refresh_token: String

var login_timeout: int = 0
var login_timer: Timer
var logged_in_user: String
var complete_session_check_wait_timer: Timer




func get_nonce(wallet_address: String) -> void:
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	GetNonce = prepared_http_req.request
	wrGetNonce = prepared_http_req.weakref
	
	var _connect: int = GetNonce.request_completed.connect(_on_get_nonce_completed)
	Utils.logger.info("Call to get nonce")
	
	var request_url: String = Utils.host + "/auth/nonce"
	var payload: Dictionary[String, String] = { "walletAddress": wallet_address }
	Utils.send_post_request(GetNonce, request_url, payload)
	
	
func _on_get_nonce_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	if status_check:
		var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
		if json_body != null:
			if json_body.has("error"):
				get_nonce_completed.emit({ "error": json_body.error })
			else:
				get_nonce_completed.emit(json_body)
		else:
			get_nonce_completed.emit({ "error": "Unknown server error" })
	else:
		get_nonce_completed.emit({ "error": "Unknown server error"})


func authenticate_wallet(wallet_address: String, nonce: String, signature: String) -> void:
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	AuthenticateWallet = prepared_http_req.request
	wrAuthenticateWallet  = prepared_http_req.weakref
	
	var _connect: int = AuthenticateWallet .request_completed.connect(_on_authenticate_wallet_completed)
	Utils.logger.info("Call to get nonce")
	
	var request_url: String = Utils.host + "/auth/authenticate/wallet"
	var payload: Dictionary[String, String] = { 
		"walletAddress": wallet_address, 
		"nonce": nonce, 
		"signatureHex": signature,
		"deviceId": OS.get_model_name()
		}
	Utils.send_post_request(AuthenticateWallet , request_url, payload)
	
	
#type AuthenticateWalletResponse struct {
	#WalletAddress string                    `json:"walletAddress"`
	#Tokens        tokenServices.TokenScheme `json:"tokens"`
	#IsNewUser     bool                      `json:"isNewUser"`
	#Message       string                    `json:"message"`
#

#type TokenScheme struct {
	#RefreshToken string `json:"refreshToken"`
	#AccessToken  string `json:"accessToken"`  
	#UserName     string `json:"userName"`    
#}

func _on_authenticate_wallet_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	if status_check:
		var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
		if json_body != null:
			if json_body.has("error"):
				authenticate_wallet_complete.emit({ "error": json_body.error })
			else:
				authenticate_wallet_complete.emit(json_body)
				if json_body is Dictionary:
					var response: Dictionary = json_body.tokens
					
					set_jwt_tokens(response)
		else:
			authenticate_wallet_complete.emit({ "error": "Unknown server error" })
	else:
		authenticate_wallet_complete.emit({ "error": "Unknown server error"})
	
	
func authenticate_google(token_id: String) -> void:
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	AuthenticateGoogle = prepared_http_req.request
	wrAuthenticateGoogle   = prepared_http_req.weakref
	
	var _connect: int = AuthenticateGoogle.request_completed.connect(_on_authenticate_google_completed)
	Utils.logger.info("Call to authenticate using google")
	
	var request_url: String = Utils.host + "api/auth/authenticate/google"
	var payload: Dictionary[String, String] = { 
		"idToken": token_id,
		"deviceId": OS.get_model_name()
		}
	Utils.send_post_request(AuthenticateGoogle, request_url, payload)
	
	
func _on_authenticate_google_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	if status_check:
		var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
		if json_body != null:
			if json_body.has("error"):
				authenticate_google_complete.emit({ "error": json_body.error })
			else:
				authenticate_google_complete.emit(json_body)
				if json_body is Dictionary:
					var body_json: Dictionary = json_body
					# Process the Google authentication response
					set_jwt_tokens(body_json)
		else:
			authenticate_google_complete.emit({ "error": "Unknown server error" })
	else:
		authenticate_google_complete.emit({ "error": "Unknown server error"})
	
	
	
#type AuthenticateWalletResponse struct {
	#WalletAddress string                    `json:"walletAddress"`
	#Tokens        tokenServices.TokenScheme `json:"tokens"`
	#IsNewUser     bool                      `json:"isNewUser"`
	#Message       string                    `json:"message"`
#

#type TokenScheme struct {
	#RefreshToken string `json:"refreshToken"`
	#AccessToken  string `json:"accessToken"`  
	#UserName     string `json:"userName"`    
#}
func set_jwt_tokens(json_body: Dictionary) -> void:
	# Check if this is a direct token response (from authenticate endpoints)
	if json_body.has("tokens"):
		var tokens: Dictionary = json_body.tokens
		if tokens.has("accessToken") and tokens.has("refreshToken"):
			Utils.logger.debug("Processing tokens from authenticate response")
			access_token = tokens.accessToken
			refresh_token = tokens.refreshToken
			
			# Get loginType from the response (wallet/google)
			if json_body.has("loginType"):
				login_type = json_body.loginType
			else:
				login_type = "unknown"
			
			# Username is always the wallet address (as per server implementation)
			var username: String = ""
			if json_body.has("walletAddress"):
				username = json_body.walletAddress
			else:
				Utils.logger.error("No walletAddress found in response")
			
			save_session(access_token, refresh_token, login_type)
			set_user_logged_in(username)
			renew_access_token_timer()
			login_complete.emit(json_body)
			return
	
	# Legacy token handling (for older responses)
	if json_body.has("accessToken"):
		Utils.logger.debug("Remember me access: " + str(json_body.accessToken))
	if json_body.has("refreshToken"):
		Utils.logger.debug("Remember me refresh: " + str(json_body.refreshToken))

		# This path seems to have incorrect structure - fixing it
		if json_body.has("accessToken") and json_body.has("refreshToken"):
			access_token = json_body.accessToken
			refresh_token = json_body.refreshToken
			if json_body.has("loginType"):
				login_type = json_body.loginType
			else:
				login_type = "legacy"

			save_session(access_token, refresh_token, login_type)
			# Username should be wallet address, but if not available, use any username field
			var username: String = ""
			if json_body.has("walletAddress"):
				username = json_body.walletAddress
			elif json_body.has("username"):
				username = json_body.username
			else:
				username = "unknown_user"
			set_user_logged_in(username)
			renew_access_token_timer()
			login_complete.emit(json_body)
	elif json_body.has("error"):
		Utils.logger.error("Login failure: " + str(json_body.error))
		login_complete.emit(json_body)
	else:
		login_complete.emit({"error": "Unknown server error"})


func auto_login_user() -> void:
	# Load saved session data
	var session_data: Dictionary = await load_session()
	Utils.logger.debug("Session data " + str(session_data))
	
	# Check if session data is available for autologin
	if session_data:
		Utils.logger.debug("Found saved session data, attempting autologin...")
		# Extract access and refresh token from the saved session data
		if session_data.has("access_token") and session_data.has("refresh_token") and session_data.has("login_type"):
			access_token = session_data.access_token
			refresh_token = session_data.refresh_token
			last_login_type = session_data.login_type
			# Handle the login types that match your server: "wallet" and "google"
			if last_login_type == 'wallet' or last_login_type == 'google':
				validate_session()
			elif last_login_type == 'decentragri' or last_login_type == 'passkey':
				# Legacy support for old login types
				validate_session()
			else:
				complete_session_check({})
		else:
			Utils.logger.debug("No saved  session data, so no autologin will be performed")
			# Set up a timer to delay the emission of the signal for a short duration
			setup_complete_session_check_wait_timer()
			complete_session_check_wait_timer.start()
	else:
		# If no saved session data is available, log the absence and initiate a delayed session check
		Utils.logger.debug("No saved session data, so no autologin will be performed")
		
		# Set up a timer to delay the emission of the signal for a short duration
		setup_complete_session_check_wait_timer()
		complete_session_check_wait_timer.start()
	
	
func load_session() -> Dictionary:
	var session_data: Variant

	if OS.get_name() == "Android":
		Utils.logger.debug("Loading session from Android plugin")
		SessionTokens.retrieve_jwt_tokens()
		session_data = await SessionTokens.jwt_retrieve_completed
	else:
		Utils.logger.debug("Loading session from local file storage")
		const path: String = "user://decentrasession.save"
		session_data = utils_static.get_data(path)

	if session_data == null or session_data.is_empty():
		var source: String
		if OS.get_name() == "Android":
			source = "Android plugin"
		else:
			source = "local storage"
		Utils.logger.debug("No session data found from " + source)
		return {}

	Utils.logger.info("Loaded session data: " + str(session_data))
	return session_data


func validate_session() -> void:
	# Prepare the HTTP request for session validation
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	ValidateSession = prepared_http_req.request
	wrValidateSession = prepared_http_req.weakref
	var _validate_session: int = ValidateSession.request_completed.connect(_on_ValidateSession_request_completed)
	
	# Log the initiation of  session validation
	Utils.logger.info("Calling  to validate an existing  session")
	# Create the payload with lookup and access tokens
	var payload: Dictionary = {}
	# Log the payload details
	Utils.logger.debug("Validate session payload: " + str(payload))
	# Construct the request URL
	var request_url: String = Utils.host + "/api/validate-session/decentra"
	# Send the POST request for session validation
	Utils.send_login_request(ValidateSession, request_url, payload)
	# Return the current script instance
	
	
func complete_session_check(session_check: Dictionary = {}) -> void:
	# Log a debug message indicating the completion of the session check
	Utils.logger.debug("completing session check")
	session_check_complete.emit(session_check)
	
	
func _on_ValidateSession_request_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	# Check the status of the HTTP response
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	
	# Handle the result based on the status check
	if status_check:
		# Parse the JSON body of the response
		var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
		if json_body == null:
			complete_session_check({ })
			return
			
		var result_body: Dictionary = json_body
		# Build a result dictionary from the JSON body

		if json_body.has("error"):
			Utils.logger.error("validate session failure: " + str(json_body.error))
		elif json_body.has("tokens"):
			# Log success and set the  as logged in
			Utils.logger.info("validate session success.")
			
			var username: String = json_body.username
			set_user_logged_in(username)
			
		if "token" in json_body.keys():
			Utils.logger.debug("Remember me access: " + str(json_body.accessToken))
			# Save the session and set the  as logged in
			access_token = json_body.token.accessToken
			refresh_token = json_body.token.refreshToken
			login_type = json_body.loginType
			
			login_complete.emit(result_body)
			save_session(access_token, refresh_token, login_type)

		# Trigger the completion of the session check with the result
		complete_session_check(result_body)
		renew_access_token_timer()
	else:
		# Trigger the completion of the session check with an empty result in case of failure
		complete_session_check({ })
	
	




#endregion


func setup_complete_session_check_wait_timer() -> void:
	# Create a new one-shot timer
	complete_session_check_wait_timer = Timer.new()
	
	# Configure the timer to be a one-shot timer with a small wait time (0.01 seconds)
	complete_session_check_wait_timer.set_one_shot(true)
	complete_session_check_wait_timer.set_wait_time(0.01)
	
	# Connect the timeout signal of the timer to the 'complete_session_check' function
	var _session_timer_signal: int = complete_session_check_wait_timer.timeout.connect(complete_session_check)
	
	# Add the timer as a child of the current node
	add_child(complete_session_check_wait_timer)


func set_user_logged_in(user_name: String) -> void:
	# Set the global variable for the logged-in user
	logged_in_user = user_name
	
	# Log information about being logged in
	Utils.logger.info("logged in as " + str(user_name))
	
	# Check for session duration configuration in the authentication settings
	if Utils.auth_config.has("session_duration_seconds") and typeof(Utils.auth_config.session_duration_seconds) == 2:
		login_timeout = Utils.auth_config.session_duration_seconds
	else:
		login_timeout = 0
	
	# Log information about the login timeout configuration
	Utils.logger.info("login timeout: " + str(login_timeout))
	
	# If a login timeout is specified, set up the login timer
	if login_timeout != 0:
		setup_login_timer()
		
		
func save_session(token_access: String, token_refresh: String, type_login: String) -> void:
	# Log debug information about the session being saved
	Utils.logger.debug("Saving session, access: " + str(token_access) + ", refresh: " + str(token_refresh))
	var session_data: Dictionary[String, String] = {
		"access_token": token_access,
		"refresh_token": token_refresh,
		"login_type": type_login
	}
	# Check if the OS is Android
	if OS.get_name() == "Android":
		SessionTokens.store_jwt_tokens(session_data)
	else:
		# Save the session data dictionary to a local file with the specified path
		utils_static.save_data("user://decentracx.save", session_data, "Saving  session: ")


func setup_login_timer() -> void:
	login_timer = Timer.new()
	login_timer.set_one_shot(true)
	login_timer.set_wait_time(login_timeout)
	var _timer_signal: int = login_timer.timeout.connect(on_login_timeout_complete)
	add_child(login_timer)
	
	
func on_login_timeout_complete() -> void:
	logout()
	
	
func logout() -> void:
	# Clear the logged-in information
	# Remove stored session if any and log the deletion success
	var delete_success: bool = remove_stored_session()
	print("delete_success: " + str(delete_success))
	
	# Emit signal indicating completion of  logout
	logout_complete.emit()
	get_tree().quit()
	
	
func remove_stored_session() -> bool:
	if OS.get_name() == "Android":
		SessionTokens.clear_jwt_tokens()
	else:
		var path: String = "user://decentracx.save"
		# Attempt to delete the file and log the result
		var delete_success: bool = utils_static.remove_data(path, "Removing session if any: " )
		return delete_success
	return true
	
	
func renew_access_token_timer() -> void:
	# Create a timer that fires every 4 minutes (240 seconds)
	var timer: SceneTreeTimer = get_tree().create_timer(200.0)
	var _renew: int = timer.timeout.connect(renew_access_token_timer)
	var _connect: int = timer.timeout.connect(request_new_access_token)
	
	
func request_new_access_token() -> void:
	# This function will be called every 4 minutes
	var prepared_http_req: Dictionary = Utils.prepare_http_request()
	RenewToken = prepared_http_req.request
	wrRenewToken = prepared_http_req.weakref
	
	var _new_token_signal: int = RenewToken.request_completed.connect(_on_RequestNewAccessToken_completed)
	Utils.logger.info("Calling to refresh access token")
	
	# Create the payload with refresh token (based on your server's RefreshTokenRequest)
	var payload: Dictionary = {
		"refreshToken": refresh_token
	}
	Utils.logger.debug("Refresh token payload: " + str(payload))
	
	# Use the correct endpoint that matches your server
	var request_url: String = Utils.host + "/auth/refresh"
	# Send the POST request for token refresh
	Utils.send_post_request(RenewToken, request_url, payload)


func _on_RequestNewAccessToken_completed(_result: int, response_code: int, headers: Array, body: PackedByteArray) -> void:
	# Check the status of the HTTP response
	var status_check: bool = Utils.logger.check_http_response(response_code, headers, body)
	# Handle the result based on the status check
	if status_check:
		var json_body: Variant = JSON.parse_string(body.get_string_from_utf8())
		if json_body == null:
			token_renew_complete.emit({})
			return
		if json_body.has("error"):
			Utils.logger.error("renew token failure: " + str(json_body.error))
			return
		
		# Based on your server's RefreshTokenResponse structure
		if json_body.has("refreshToken") and json_body.has("accessToken"):
			Utils.logger.debug("Token refresh successful - New access token: " + str(json_body.accessToken))
			# Update tokens
			refresh_token = json_body.refreshToken
			access_token = json_body.accessToken
			save_session(access_token, refresh_token, login_type)
			token_renew_complete.emit(json_body)
		else:
			Utils.logger.error("Invalid refresh token response structure")
			token_renew_complete.emit({"error": "Invalid response structure"})
	else:
		# Trigger the completion of the session check with an empty result in case of failure
		token_renew_complete.emit({})
