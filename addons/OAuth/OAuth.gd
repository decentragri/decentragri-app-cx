extends Node


signal on_google_signin_success(token: String)
signal on_google_signin_failed(token: String)

var android_plugin: Object



func _ready() -> void:
	var plugin_name: String = "OAuth"
	if not android_plugin:
		if Engine.has_singleton(plugin_name):
			print("OAuth plugin found!")
			android_plugin = Engine.get_singleton(plugin_name)
			connect_signals()
		else:
			printerr("OAuth plugin found!")
			
			
func connect_signals() -> void:
	android_plugin.on_google_signin_success.connect(_on_google_signin_success)
	android_plugin.on_google_signin_failed.connect(_on_google_signin_failed)
	
	
func sign_in_google() -> void:
	if OS.get_name() == "Android":
		android_plugin.signInGoogle()
		
		
func _on_google_signin_success(token: String) -> void:
	on_google_signin_success.emit(token)
	
	
func _on_google_signin_failed(token: String) -> void:
	on_google_signin_failed.emit(token)
	
	
