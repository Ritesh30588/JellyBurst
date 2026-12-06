extends Node
## AdMob preparation layer.
##
## No native AdMob plugin is bundled (Godot 4.7 + this environment has no
## verified compatible AdMob plugin). Rewarded/interstitial calls therefore
## fall back to a deterministic in-game grant so the game still works offline.
## See docs/MONETIZATION_GUIDE.md for the exact integration steps.

const TEST_REWARDED_ID := "ca-app-pub-3940256099942544/5224354917"
const TEST_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/1033173712"

var ads_removed: bool = false
var _interstitial_count := 0

func _ready() -> void:
	ads_removed = bool(SaveManager.data.get("ads_removed", false))

func is_rewarded_available() -> bool:
	return true

func show_rewarded(placement: String, on_reward: Callable) -> void:
	# Fallback: grant immediately. Replace with plugin call when integrated.
	print("[Ads] rewarded fallback granted for placement: ", placement)
	if on_reward.is_valid():
		on_reward.call()

func maybe_show_interstitial(placement: String) -> void:
	_interstitial_count += 1
	# Frequency limit: only every 3rd eligible break, never mid-level.
	if ads_removed or _interstitial_count % 3 != 0:
		return
	print("[Ads] interstitial placeholder at: ", placement)
