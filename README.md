# Starling Inspector

The Starling Inspector is an AS3 library which will enable display list inspection of your [Starling Framework](https://github.com/Gamua/Starling-Framework) project. This project is relying on the Starling version of [Feathers UI](https://github.com/feathersui/feathersui-starling).

👉 Beware: the project is currently in its early stage, you might encounter issues while using it.

![](demo/media/images/Starling-Inspector-Demo.png)

## ⭐ Key features

- Inspect your scene without using a debugger
- Tweak your scene objects live
- Customize your inspector if needed

## ▶️ Try it!

Go to the [demo](./demo/) folder, configure the project & run it.

## ⌨️ How to use?

The panels are shown in a layer of your choice: set `InspectorConfiguration.ROOT_LAYER` before using any panel.

### 🎛️ Display List Inspector

In order to start exploring a `Display Object Container`, check the following snippet:

```actionscript
private var _scene:Sprite; // Your scene root object
private var _inspectorLayer:Sprite;
private var _displayListInspectorPanel:DisplayListInspectorPanel;

public function setupInspector():void
{
	// Setup the inspector layer, above the scene
	_inspectorLayer = new Sprite();
	addChild(_inspectorLayer);

	// Setup the inspector configuration, before any panel is used
	InspectorConfiguration.ROOT_LAYER = _inspectorLayer;

	// Create the Display List Inspector Panel, showing the scene root in the tree
	_displayListInspectorPanel = new DisplayListInspectorPanel(_scene, true);
	_displayListInspectorPanel.height = Starling.current.nativeStage.stageHeight;
	_inspectorLayer.addChild(_displayListInspectorPanel);
}
```

- The second parameter (`includeRoot`) tells whether the root itself is an item of the tree, or only its children
- Objects added to `ignoreList` are left out of the tree, with their children, from the next refresh (`updateEntries()`
  or the panel's refresh button)
- Selecting an item, in the tree or with `selectObject()`, inspects its object with the shared object inspector (see
  below), whether the panel is shown or not

Feel free to checkout the demo for more usage examples.

### 🔍 Object Inspector

Any object can be inspected with the shared object inspector, shown in the root layer:

```actionscript
// Inspect an object (null to close the inspector)
ObjectInspectorPanel.instance.object = myObject;
```

Its public variables & accessors become entries, sorted by name, followed by a button for each method without parameter
(`ignoredMethods` lists the methods to leave out, `dispose` by default):

| Member | Entry |
|--------|-------|
| `Boolean` | Check box |
| `Number` | Slider with guessed limits (see below), from 0 to 1 when the name contains `alpha` |
| `Number` named `rotation` or `angle` | Slider in degrees, from -180 to 180 (radians in the object) |
| `int` & `uint` | Slider of whole steps, with guessed limits |
| `uint` whose name contains `color` | Color (RGB) with a color selector |
| `String` | Text input, or a list of choices when the name contains `blendMode` or `textureSmoothing` |
| `Texture` | Texture preview, opening a larger preview when tapped, showing the texture information while hovered, & button inspecting the texture |
| Any other object | Button inspecting the referenced object, the back button returning to the previous one |

Read-only members are shown disabled, write-only members are left out.

The slider limits are guessed from the value at the inspection: a positive `Number` goes from a tenth to ten times its
value, a negative one ten times its value on each side of zero, & a zero or not finite one from -100 to 100, in 100
steps. The limits are not enforced on typed values. `Number` members (rotations apart) can set their limits with the
`Inspectable` metadata:

```actionscript
[Inspectable(min=0, max=5, step=0.5)]
public var speed:Number = 1;
```

The compiler drops this metadata unless told to keep it: add `"keep-as3-metadata": ["Inspectable"]` to the
`compilerOptions` of your application's `asconfig.json` (or `-keep-as3-metadata+=Inspectable` to the compiler
arguments).

### ♻️ Lifecycle & ownership

- `close()` removes a panel from its parent, to be shown again later; `close(true)` disposes it as well. The close
  button of the header disposes the panels made for one use (`disposesOnClose`), as the texture importation & texture
  picker panels, which also dispose themselves once a texture is imported or selected
- A texture entry keeps its preview panel once closed, to show it again, and disposes it with the entry or once the
  entry has no texture
- A body set with `body` stays owned by its creator: a panel only disposes the default body it created, once replaced.
  A tab panel owns its tab bodies: it disposes a body replaced with `replaceTabBody`, and all of them when disposed
- Entries listen to their components only while on stage, so they can be created before being shown
- The object inspector, the color selector & the slider configuration panel are shared by all the inspectors: created
  at their first use & kept, until disposed (see `InspectorConfiguration.disposeSharedPanels()` below). A disposed
  `ObjectInspectorPanel.instance` is replaced by a new panel at the next access
- The panel returned by `IInspectable.getInspector()` is owned by the caller, which shows, closes & disposes it

### 🖌️ Customize inspector styles

The style of the inspector is based on your current `Feathers UI` theme (see [Feathers themes](https://feathersui.com/learn/as3-starling/themes)).
For further customization, check the following class: `InspectorConfiguration`.

```actionscript
// Change the style used for panel title
InspectorConfiguration.STYLE_NAME_LABEL_PANEL_TITLE = "custom-inspector-panel-title-style";

// Change the padding between components
InspectorConfiguration.COMPONENTS_PADDING = 12;
```

Panels read the configuration when they are created. To change it once panels were used (for instance when switching
between two parts of an application), dispose the panels shared by all the inspectors (object inspector, color selector
& slider configuration panel), so that they are created again with the new configuration:

```actionscript
InspectorConfiguration.COMPONENTS_PADDING = 6;
InspectorConfiguration.disposeSharedPanels();
```

To show a resize cursor of your own over the panel edges & corners, follow `PanelResizer.stateChanged`.

## 📦 How to install?

- Use the `.swc` file provided in each release.

or

- Checkout this repository & add `src` folder in your `classpath` or copy paste the content of the `src` folder in your source folder.

Don't forget to include dependencies (see below).

## 🔨 How to build?

The project is set up for Visual Studio Code with the ActionScript & MXML extension.

The AIR SDK path set in the `.vscode/settings.json` files (root & `demo`) is the one of the author: change `as3mxml.sdk.framework` to your own AIR SDK path locally, without committing it.

The projects can also be built from a terminal, from the repository root:

```powershell
npx --yes asconfigc --sdk <air-sdk-path> --project asconfig.json       # library (SWC)
npx --yes asconfigc --sdk <air-sdk-path> --project demo/asconfig.json  # demo
```

## 🔗 Minimum Requirements

- [Adobe AIR SDK](https://airsdk.wxlift.com) 33.1 or later (tested with 33.1 & 51.3)

## 🖇 Dependencies (included in `libs` folder)

- [Starling Framework](https://github.com/Gamua/Starling-Framework) 2.8, under the Simplified BSD License: see [libs/README.md](libs/README.md)
- [Feathers UI](https://github.com/feathersui/feathersui-starling) 4.1.1, under the Simplified BSD License: see [libs/README.md](libs/README.md)
- [AS3 Signals](https://github.com/robertpenner/as3-signals) 0.9, under the MIT License: see [libs/README.md](libs/README.md)

## 🧪 Tests

The [test](./test/) folder holds the automated tests of the library, run headless with the AIR SDK. See its README for the commands & the covered behavior.