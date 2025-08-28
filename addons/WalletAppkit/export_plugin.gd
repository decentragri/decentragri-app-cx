@tool
extends EditorPlugin

# A class member to hold the editor export plugin during its lifecycle.
var export_plugin : AndroidExportPlugin

func _enter_tree() -> void:
	# Initialization of the plugin goes here.
	export_plugin = AndroidExportPlugin.new()
	add_export_plugin(export_plugin)


func _exit_tree() -> void:
	# Clean-up of the plugin goes here.
	remove_export_plugin(export_plugin)
	export_plugin = null


class AndroidExportPlugin extends EditorExportPlugin:
	# TODO: Update to your plugin's name.
	var _plugin_name: String = "WalletAppkit"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		if platform is EditorExportPlatformAndroid:
			return true
		return false

	func _get_android_libraries(_platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		if debug:
			return PackedStringArray([_plugin_name + "/bin/debug/" + _plugin_name + "-debug.aar"])
		else:
			return PackedStringArray([_plugin_name + "/bin/release/" + _plugin_name + "-release.aar"])

	func _get_android_dependencies(_platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		# TODO: Add remote dependices here.
		if debug:
			return PackedStringArray([
				# Reown WalletConnect dependencies
				"com.reown:android-core:1.4.6",
				"com.reown:appkit:1.4.6",
				"org.web3j:core:5.0.0",
				# Kotlin & coroutines
				"org.jetbrains.kotlin:kotlin-stdlib:2.0.20",
				"androidx.core:core-ktx:1.12.0",
				"org.jetbrains.kotlinx:kotlinx-coroutines-core:1.7.3",
				"org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.3",
				"org.web3j:core:5.0.0"
			])
		else:
			return PackedStringArray([
				# Reown WalletConnect dependencies
				"com.reown:android-core:1.4.6",
				"com.reown:appkit:1.4.6",
				"org.web3j:core:5.0.0",
				
				# Kotlin & coroutines
				"org.jetbrains.kotlin:kotlin-stdlib:2.0.20",
				"androidx.core:core-ktx:1.12.0",
				"org.jetbrains.kotlinx:kotlinx-coroutines-core:1.7.3",
				"org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.3",

			])

	func _get_name() -> String:
		return _plugin_name
