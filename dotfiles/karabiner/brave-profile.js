// brave-profile.js PROFILE_DIR PROFILE_NAME: Hyper+C / Hyper+Shift+C
// in karabiner.json, the app-toggle.sh of one Brave profile. PROFILE_DIR is the
// profile's folder (Default, Profile 1...: the end of Profile Path in
// brave://version), PROFILE_NAME its name in Brave's profile menu.
//
// Hides Brave (both profiles: hiding is per app) if a window of this profile is
// in front, brings that profile's newest window to the front if it has one, and
// otherwise opens a window in it.
// Brave ends a window's title with " - <profile name>" when there's more than
// one profile. (The name is an argument because macOS keeps other apps out of
// Brave's Application Support, where Local State lists the names.)
//
// Raising a window goes through System Events, so it needs Accessibility for
// karabiner_console_user_server, and the first run asks to let it control
// System Events.
ObjC.import("AppKit");

const BUNDLE = "com.brave.Browser";

function run(argv) {
	const [dir, name] = argv;
	if (!dir || !name) throw new Error("usage: brave-profile.js PROFILE_DIR PROFILE_NAME");

	const brave = $.NSRunningApplication.runningApplicationsWithBundleIdentifier(BUNDLE).firstObject;
	if (brave.isNil()) return openProfile(dir);

	const suffix = " - " + name;
	const proc = Application("System Events").processes.whose({ bundleIdentifier: BUNDLE })[0];
	const mine = (w) => {
		try {
			return w.name().endsWith(suffix);
		} catch (e) {
			return false;
		}
	};
	const windows = proc.windows(); // front to back

	if (brave.active && windows.length && mine(windows[0])) {
		brave.hide;
		return;
	}

	const win = windows.find(mine);
	if (!win) {
		// stderr lands in Karabiner's console_user_server.log
		console.log(`no Brave window ends with "${suffix}": ${JSON.stringify(proc.windows.name())}`);
		return openProfile(dir);
	}

	brave.unhide;
	const minimized = win.attributes.byName("AXMinimized");
	if (minimized.value()) minimized.value = false;
	win.actions.byName("AXRaise").perform();
	proc.frontmost = true;
}

function openProfile(dir) {
	const app = Application.currentApplication();
	app.includeStandardAdditions = true;
	app.doShellScript(`open -na 'Brave Browser' --args --profile-directory=${quoted(dir)}`);
}

function quoted(s) {
	return "'" + s.replace(/'/g, "'\\''") + "'";
}
