SHELL := /bin/bash

SIM_NAME := Moo iPhone 17 Pro
SIM_TYPE := com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro
BUNDLE_ID := si.wlkr.moo
export DEVICE

.PHONY: project sim device upload family clean

project:
	xcodegen generate

sim: project
	@set -euo pipefail; \
	sim_id=$$(xcrun simctl list devices available --json | jq -r --arg name "$(SIM_NAME)" '[.devices[][] | select(.name == $$name)][0].udid // empty'); \
	if [[ -z "$$sim_id" ]]; then \
		runtime=$$(xcrun simctl list runtimes --json | jq -er '[.runtimes[] | select(.isAvailable and (.identifier | startswith("com.apple.CoreSimulator.SimRuntime.iOS-"))) | {identifier, version: (.version | split(".") | map(tonumber))}] | max_by(.version).identifier'); \
		sim_id=$$(xcrun simctl create "$(SIM_NAME)" "$(SIM_TYPE)" "$$runtime"); \
	fi; \
	xcrun simctl bootstatus "$$sim_id" -b; \
	xcodebuild -quiet -project Moo.xcodeproj -scheme Moo -configuration Debug \
		-destination "platform=iOS Simulator,id=$$sim_id" -derivedDataPath build/sim \
		CODE_SIGNING_IDENTITY=- build; \
	xcrun simctl install "$$sim_id" build/sim/Build/Products/Debug-iphonesimulator/Moo.app; \
	xcrun simctl launch "$$sim_id" "$(BUNDLE_ID)"

device: project
	@set -euo pipefail; \
	device="$${DEVICE:-}"; \
	if [[ -z "$$device" ]]; then \
		device=$$(xcrun xcdevice list --timeout 4 | jq -r '[.[] | select(.available and (.simulator == false) and .platform == "com.apple.platform.iphoneos" and (.modelCode | startswith("iPhone")))][0].identifier // empty'); \
	fi; \
	if [[ -z "$$device" ]]; then \
		echo "No connected paired iPhone found. Set DEVICE to its UDID." >&2; \
		exit 1; \
	fi; \
	xcodebuild -quiet -project Moo.xcodeproj -scheme Moo -configuration Debug \
		-destination "platform=iOS,id=$$device" -derivedDataPath build/device \
		-allowProvisioningUpdates build; \
	xcrun devicectl device install app --device "$$device" build/device/Build/Products/Debug-iphoneos/Moo.app

upload: project
	@set -euo pipefail; \
	rm -rf build/Moo.xcarchive build/export; \
	xcodebuild -quiet -project Moo.xcodeproj -scheme Moo -configuration Release \
		-destination generic/platform=iOS -archivePath build/Moo.xcarchive -allowProvisioningUpdates archive; \
	xcodebuild -exportArchive -archivePath build/Moo.xcarchive -exportOptionsPlist release/ExportOptions.plist \
		-exportPath build/export -allowProvisioningUpdates; \
	release/send-to-family.mjs "$(NOTES)"

# Send the current build to the Family TestFlight group. NOTES="..." sets What to Test.
family:
	@release/send-to-family.mjs "$(NOTES)"

clean:
	rm -rf build
