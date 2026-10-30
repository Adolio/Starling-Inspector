# Test Project

Automated tests of the library (`src`), run through `adl` without showing a window.

The test framework lives in `src/ch/adolio/test` and stays independent of the library. The tests of the library live
in `src/ch/adolio/display/ui/inspector/test`, where they are registered in `TestMain.as`, either as synchronous
(`ITest`) or asynchronous (`ITestAsync`) tests. When adding, removing or extending a test, update the coverage below.

## Running

From the repository root, with `<air-sdk-path>` the path of an AIR SDK (33.1 or later, tested with 33.1 & 51.3):

```powershell
npx --yes asconfigc --sdk <air-sdk-path> --project test/asconfig.json --debug=true
& "<air-sdk-path>/bin/adl.exe" test/bin/application.xml test/bin
```

The run prints `All N test(s) passed.` and exits with code 0, or 1 when a test fails. Build in debug mode
(`--debug=true`): the stack traces of failures then give the file & line of the failed assertion.

The tests need a GPU: `TestMain` starts Starling in the hidden window, since Feathers components need a Stage3D
context to validate. Starling is never started, so nothing is rendered and the juggler does not advance. The Feathers
`MinimalDesktopTheme` of the demo is applied, as the inspector relies on a theme to size its components.

An uncaught error aborts the run with exit code 1. An asynchronous test which does not report its result within 60
seconds fails (set in `TestMain`, generous for a loaded machine).

## Writing Tests

- Add the panels & entries under `InspectorConfiguration.ROOT_LAYER`: entries only listen to their components while on
  stage. Remove (and dispose) them at the end of the test, but never dispose the root layer itself: it is shared by
  all the tests
- Close `ObjectInspectorPanel.instance` at the end of a test which inspects an object
- Restore the `InspectorConfiguration` values a test changes, then call `InspectorConfiguration.disposeSharedPanels()`
  if shared panels were created meanwhile, so that the next tests get panels of the default configuration
- Check that a display object was disposed with `DisposalProbe`, and that a panel was disposed with its `isDisposed`
- Simulate touches with `TouchSimulator` (touch, tap & drag): it dispatches a `TouchEvent` on the touched object, with
  a `Touch` whose target, phase, global position & tap count are set. Touches of other fingers (or of a mouse hovering
  elsewhere) can be added to the same events, listed first as Starling may do
- The juggler does not advance: call `advanceTime` on an animated panel (`ObjectInspectorPanel`) to run one frame of
  its updates
- Simulate the user through the components exposed by the entries (`slider`, `valueTextInput`, `check`, `pickerList`,
  ...): set their value, or dispatch the event the entry listens to (`Event.TRIGGERED` on a button,
  `FeathersEventType.ENTER` or `FOCUS_OUT` on a text input)
- Feathers components are not validated on their own (the juggler does not advance): call `validate()` before checking
  a size that depends on a later validation
- Test the texture importation through `AssetManagerTextureImportPanel.importBitmap`, or `importFile` with files
  written to a temporary directory: the file selection opens a native dialog
- Keep loops out of `finally` blocks, in a method called from the block: the compiler can make a `finally` block
  containing a `for each` loop rethrow the loop index instead of the pending error

## Coverage

| Test | Covered behavior |
|------|------------------|
| `InspectionUtilsTest` | Object names (named & unnamed display objects, plain & packaged classes), null or empty strings, clamping (inclusive bounds), nested children lookup, numbers rounded to a count of decimals without trailing zeros, fitting & scaling keeping the ratio (objects without width or height left as they are) |
| `ColorConversionTest` | RGB channels combination & extraction (alpha channel ignored), hexadecimal color text (padded to six digits), its parsing (prefixes, spaces) & the rejection of texts which are not colors |
| `ColorSelectorPanelTest` | RGB channels as whole values from 0 to 255, set color shown without notification, channel changes applied & notified |
| `InspectorPanelTest` | Default & minimum sizes, title, entries added (width following the panel, inspector set), refresh of the entries, separators, entries removal & disposal, closing without & with disposal, disposal flag, height following the entries added after the construction, set height kept, default body disposed once replaced & set body left to its owner |
| `InspectorBodyTest` | Entries sorted (regardless of the case, unnamed entries first) & removed (with & without disposal) in bodies with & without entries container, sorted entries shown in the places of entries, other children of the container kept |
| `InspectorPanelPlacementTest` | In a moved & scaled layer: panel kept within the screen (each edge), oversized panel reduced to the screen size, dragging & resizing following the touch (resizing limited by the screen, other touches elsewhere ignored), edge & corner resizers grabbed across the outline (from outside the panel too, panel bounds unchanged) extending their edges only (opposite edges kept, shrinking stopped at the minimum size, extending at the screen), none on a panel which cannot be resized, resizer state (hovered, dragged on & off the resizer, released) notified on changes only, panel free from the screen bounds when disabled (stage addition & height setup, enabled by default, panel left where a container positioned afterwards places it), color selector opened aside its panel at the height of the touch |
| `SimpleEntriesTest` | Check, text input, label, action & object reference entries: initial value, user change applied, silent refresh & programmatic values, read-only entries disabled, untitled label, action called only while on stage, reference inspection request & disabled button without reference or request function, reference refreshed (button enabled & named once set, renamed when changed, disabled once cleared), check, picker list, slider, text area, text input & toggle switch entries enabled only with a setter |
| `SliderInspectorEntryTest` | Initial value & range, slider change applied (immediately or not, depending on the option), silent programmatic value & refresh, typed value applied on enter & focus loss (or while typing, depending on the options), clamping of typed values (enabled & disabled), texts which are not a number rejected when committed (current value shown again) & kept while typing, committed text left unedited not applied (rounded value kept), committed value applied once & shown as applied (clamping included), read-only entry, number precision from the range & explicit precision, configuration panel (limits & step kept for texts which are not numbers, applied otherwise, value clamped by new limits applied to the object) |
| `PickerListInspectorEntryTest` | Initial selection, user selection applied with the whole item, silent refresh & programmatic selection, items update with selection from the current value, refresh & programmatic selection using the updated items, no selection & no setter call for a value without item, object & null values, read-only entry, blend mode & texture smoothing entries applying the value (disabled when read-only) |
| `ColorInspectorEntryTest` | Initial color, silent programmatic color & refresh, padded text, typed color applied once committed (enter & focus loss) in any notation, unchanged & invalid texts showing the current color again, read-only entry not editable & without color selector, preview shown for an entry height too small for it |
| `TextureInspectorEntryTest` | Preview of the texture & of the refreshed texture, preview without texture, hand cursor only over a texture, alias from an asset manager, selection enabled only with an asset manager & a setter, no GPU memory used by entries without texture, preview panel opened by a tap (not by a touch moving away, nor without texture) showing the texture & following the refreshed texture, closed panel shown again with the current texture, panel disposed without texture & with the entry, panel opened aside the panel of the entry (again once closed), open panel brought in front where it is, power of two flag as fifth parameter, inspect button shown only with a request function (within the entry), enabled only with a texture (set afterwards, then cleared), requesting the inspection of the current texture, layout as the other entries at several widths (title, preview of the configured size, buttons sharing the rest equally up to the right padding, with & without inspect button) |
| `TexturePreviewPanelTest` | Preview fitting the width of the body (padding included) with the panel height following it, following the panel width & a new texture, fitting a set height (kept when the width changes), texture information (alias or none, sizes rounded to one decimal) shown only while the texture is hovered or pressed (hidden once left, dragged away, released by a lifted finger & when the panel is shown again) without changing the content size |
| `ObjectInspectorPanelTest` | Inspection of an object (title, panel added to the root layer), entry type of each kind of member (booleans, numbers, integers, strings, colors, blend modes, alpha, rotation, metadata, references, textures, read-only accessors), write-only accessors skipped, guessed limits (positive & negative numbers, numbers which are not finite, whole steps for integers, integers at the bounds of their type), metadata limits (inverted included), edits applied to the object (rotation in degrees), methods without parameter called, methods with parameters & ignored methods skipped, members sorted by name then the methods sorted by name, navigation to a referenced object & to a texture (writable & read-only), refresh, closing, panel hidden without object, another panel than the singleton showing itself & navigating on its own, bounds overlay of an inspected display object (below the panel, following the object, removed while the object or the panel is off stage, none for other objects), member which cannot be read shown with the reason (others inspected), last value kept when a member cannot be read anymore, rejected value replaced by the value of the object, Starling stage transformations read-only, disposal while on stage (juggler & overlay released, new singleton created) |
| `DisplayListInspectorPanelTest` | Tree items with & without the root, parents of nested items, ignore list applied on refresh, selected object inspected by the object inspector once on stage & before stage addition, selection & inspection (navigation included) kept by a refresh, object inspector hidden by a deselection, height following the tree (limited by the screen), tree of the configured style name |
| `InspectorTabPanelTest` | Tabs added, first tab selected by default & shown on stage, tab selection (through the panel & the tab bar, before & after stage addition), replacement of the selected & of another tab body (replaced bodies disposed), all tab bodies disposed with the panel, tab body replaced & tab selected while the panel is added to the stage, height following the tallest tab body (entries added after the tabs, same height for every tab), set height kept when adding a tab |
| `AssetManagerTextureImportPanelTest` | Bitmap imported as a texture of the asset manager under its alias (notified, panel closed & disposed), importation refused for a taken alias (existing texture kept, error naming the alias, panel kept open & usable) & for a size which is not a power of two while required |
| `SharedPanelsTest` | Shared object inspector, color selector & slider configuration panel disposed (removed when shown), new ones created at the next use with the current configuration |
| `ConfigurationTest` | Defaults of the configurable sizes & colors kept from before, entry left & right paddings, texture entry preview size & height, panel minimum size, close button maximum width, tab bar color, texture list item size, preview size & color (shown again once unselected), texture preview information color, alpha, padding & value label style followed by the components created afterwards |
| `AssetManagerTextureImportFileTest` | Image file in a path with spaces & accents imported under the file name (without extension, or whole), importation refused with an error naming the file for a file which is not an image, a SWF file (its code not run) & a missing file (panel kept open), nothing imported by a panel closed while loading |
| `AssetManagerTexturesPickerPanelTest` | Title without power of two flag, picker kept when closed without disposal, disposed by its close button with its listeners released, list showing a row of items between the filter & the buttons at the first opening & at the smallest height |
| `AssetManagerTextureListItemTest` | Selection by a tap, direct validation once by a double tap, no selection by a hover, a move or a touch elsewhere, smaller properties text without changing the styles of the theme, item created without theme |

When fixing a bug, add a test reproducing it first.

## Expected Logs

`[Starling] Warning: invalid font size in 'PF Ronda Seven' font.` is expected: it comes from the bitmap font of the
Feathers `MinimalDesktopTheme`.

`Unsupported access for field 'writeOnly': writeonly` is expected, once per inspection: `ObjectInspectorPanelTest`
inspects an object with a write-only accessor several times, which the object inspector skips.

`Impossible to read the member 'unstable': Unstable member` (twice) & `Impossible to write the member 'rejecting':
Rejected value 9` are expected: `ObjectInspectorPanelTest` inspects members which cannot be read or written.
