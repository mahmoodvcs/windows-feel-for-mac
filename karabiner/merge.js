// Merges our rules into Karabiner-Elements' config without touching your other rules.
// Our rules are the ones whose description starts with one of PREFIXES
// ("MacPort:" is the prefix from before the rename).
// Runs with macOS's built-in JavaScript (no Node/Python needed):
//   osascript -l JavaScript merge.js <karabiner.json> <rules.json>
//   osascript -l JavaScript merge.js <karabiner.json> --remove
ObjC.import('Foundation');

const PREFIXES = ['Windows feel:', 'MacPort:'];

function readJSON(path) {
  const text = $.NSString.stringWithContentsOfFileEncodingError($(path), $.NSUTF8StringEncoding, null);
  if (text.isNil()) return null;
  return JSON.parse(ObjC.unwrap(text));
}

function run(argv) {
  const configPath = argv[0];
  const remove = argv[1] === '--remove';
  const ours = remove ? { rules: [] } : readJSON(argv[1]);
  if (!ours) throw new Error('Cannot read ' + argv[1]);

  const config = readJSON(configPath) || { global: { show_in_menu_bar: true }, profiles: [] };
  config.profiles = config.profiles || [];
  let profile = config.profiles.find(p => p.selected) || config.profiles[0];
  if (!profile) {
    profile = { name: 'Default profile', selected: true };
    config.profiles.push(profile);
  }

  profile.complex_modifications = profile.complex_modifications || {};
  const others = (profile.complex_modifications.rules || [])
    .filter(r => !PREFIXES.some(p => String(r.description || '').startsWith(p)));
  profile.complex_modifications.rules = ours.rules.concat(others);

  if (!remove) {
    profile.virtual_hid_keyboard = Object.assign(
      { keyboard_type_v2: 'ansi' }, profile.virtual_hid_keyboard || {});
  }

  const ok = $(JSON.stringify(config, null, 4))
    .writeToFileAtomicallyEncodingError($(configPath), true, $.NSUTF8StringEncoding, null);
  if (!ok) throw new Error('Cannot write ' + configPath);

  return remove
    ? 'Karabiner: Windows feel rules removed from profile "' + profile.name + '"'
    : 'Karabiner: ' + ours.rules.length + ' Windows feel rules active in profile "' + profile.name + '"';
}
