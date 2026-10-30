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

## What to Test

A test stays only when a plausible change could break the behavior without anyone noticing on a quick manual check.
Keep a test when it:

1. Reproduces a real bug whose regression would go unnoticed: leaks & disposal, values written to the inspected object,
   coordinate spaces, cases depending on data, on the hardware (multi-touch, hover) or on the setup (no theme, small
   sizes)
2. Guards a contract other code relies on, whose break shows far from its cause: lifecycle & ownership, silent
   programmatic values & refreshes, the public API used by applications (constructor parameters, callbacks, signals)
3. Covers pure logic with edge cases hard to check by hand (conversions, parsing, guessed limits, rounding, fitting),
   its plain cases left out

Leave out the tests below, a probe in a scratch copy being enough while fixing:

- Tests restating the code: defaults, getters, settings & style names assigned, configuration values followed by the
  components
- Tests checking what is seen at first sight: positions, sizes, layout, titles, cursors, colors, hover feedback, enabled
  states, even when they reproduce a bug
- Tests pinning a detail of the theme or of Feathers

Within a test, keep only the assertions meeting this threshold.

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
| `InspectionUtilsTest` | Nested children lookup, numbers rounded to a count of decimals without trailing zeros, fitting keeping the ratio (objects without width or height left as they are) |
| `ColorConversionTest` | RGB channels combination & extraction (alpha channel ignored), hexadecimal color text (padded to six digits), its parsing (prefixes, spaces) & the rejection of texts which are not colors |
| `ColorSelectorPanelTest` | Set color not notified, channel changes applied & notified |
| `InspectorPanelTest` | Closing without & with disposal, default body disposed once replaced & set body left to its owner |
| `InspectorBodyTest` | Entries sorted (regardless of the case, unnamed entries first) & removed (with & without disposal) in bodies with & without entries container, other children of the container kept |
| `InspectorPanelPlacementTest` | In a moved & scaled layer: panel kept within the screen (each edge), oversized panel reduced to the screen size, dragging & resizing following the touch (other touches elsewhere ignored), edge & corner resizers grabbed across the outline (from outside the panel too, panel bounds unchanged) extending their edges only (opposite edges kept, shrinking stopped at the minimum size, extending at the screen), resizer state notified on changes only (cleared when disposed through an ancestor), panel left where a container positioned afterwards places it, color selector at the height of the touch |
| `SimpleEntriesTest` | Check & text input entries: user change applied, silent refresh & programmatic values; action called only while on stage; check, picker list, slider, text area, text input & toggle switch entries enabled only with a setter |
| `SliderInspectorEntryTest` | Slider change applied (immediately or not, depending on the option), silent programmatic value & refresh, typed value applied on enter & focus loss (or while typing, depending on the options), clamping of typed values (enabled & disabled), texts which are not a number rejected when committed & kept while typing, committed text left unedited not applied (rounded value kept), committed value applied once & shown as applied, configuration panel (limits & step kept for texts which are not numbers, value clamped by new limits applied to the object) |
| `PickerListInspectorEntryTest` | User selection applied with the whole item, silent refresh & programmatic selection, items update with selection from the current value, refresh & programmatic selection using the updated items, no setter call for a value without item, object & null values, blend mode & texture smoothing entries applying the value |
| `ColorInspectorEntryTest` | Silent programmatic color & refresh, typed color applied once committed (enter & focus loss) in any notation, unchanged & invalid texts not applied, preview shown for an entry height too small for it |
| `TextureInspectorEntryTest` | No GPU memory used by entries without texture, preview panel opened by a tap (not by a touch moving away, nor without texture) following the refreshed texture, closed panel shown again with the current texture, panel disposed without texture & with the entry, power of two flag as fifth parameter, inspection enabled only with a texture (set afterwards, then cleared) & requested for the current texture |
| `ObjectInspectorPanelTest` | Guessed limits (positive & negative numbers, numbers which are not finite, whole steps for integers, integers at the bounds of their type), metadata limits (inverted included), edits applied to the object (rotation in radians), object & entries released when closing, member which cannot be read shown with the reason (others inspected), last value kept when a member cannot be read anymore, rejected value replaced by the value of the object, Starling stage transformations read-only, disposal while on stage (juggler & overlay released, new singleton created) |
| `InspectorTabPanelTest` | Replaced tab bodies disposed (selected tab & another one), all tab bodies disposed with the panel |
| `AssetManagerTextureImportPanelTest` | Bitmap imported as a texture of the asset manager under its alias (notified, panel closed & disposed), importation refused for a taken alias (existing texture kept, panel kept open & usable) & for a size which is not a power of two while required |
| `SharedPanelsTest` | Shared object inspector, color selector & slider configuration panel disposed (removed when shown), new ones created at the next use |
| `AssetManagerTextureImportFileTest` | Image file in a path with spaces & accents imported under the file name (without extension, or whole), importation refused with an error naming the file for a file which is not an image, a SWF file (its code not run) & a missing file (panel kept open), nothing imported by a panel closed while loading |
| `AssetManagerTexturesPickerPanelTest` | Picker kept when closed without disposal, disposed by its close button with its listeners released |
| `AssetManagerTextureListItemTest` | Direct validation once by a double tap, no selection by a hover, a move or a touch elsewhere, smaller properties text without changing the styles of the theme, item created without theme |

When fixing a bug, reproduce it first: with a test when it meets the threshold above, otherwise with a probe in a
scratch copy.

## Expected Logs

`[Starling] Warning: invalid font size in 'PF Ronda Seven' font.` is expected: it comes from the bitmap font of the
Feathers `MinimalDesktopTheme`.

`Unsupported access for field 'writeOnly': writeonly` is expected, once per inspection: `ObjectInspectorPanelTest`
inspects an object with a write-only accessor several times, which the object inspector skips.

`Impossible to read the member 'unstable': Unstable member` (twice) & `Impossible to write the member 'rejecting':
Rejected value 9` are expected: `ObjectInspectorPanelTest` inspects members which cannot be read or written.
