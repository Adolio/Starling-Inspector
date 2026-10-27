# Starling Inspector

The Starling Inspector is an AS3 library which will enable display list inspection of your [Starling Framework](https://github.com/Gamua/Starling-Framework) project. This project is relying on the Starling version of [Feathers UI](https://github.com/feathersui/feathersui-starling).

👉 Beware: the project is currently in its early stage, you might encounter issues while using it.

![](demo/media/images/Starling-Inspector-Demo.png)

## ⭐ Key features

- Inspect your scene without using a debugger
- Tweak your scene objects live
- Customize your inspector if needed

## ▶️ Try it!

Go to the [demo](./demo/) folder, configure the project & run it or if you get the latest release, the demo binary should be available in the archive.

## ⌨️ How to use?

### 🎛️ Display List Inspector

In order to start exploring a `Display Object Container`, check the following snippet:

```actionscript
private var _scene:Sprite; // Your scene root object
private var _inspectorLayer:Sprite;

public function setupInspector()
{
	// Setup the inspector layer
	_inspectorLayer = new Sprite();
	addChild(_inspectorLayer);

	// Setup the inspector configuration
	InspectorConfiguration.ROOT_LAYER = _inspectorLayer;

	// Create the Display List Inspector Panel
	_displayListInspectorPanel = new DisplayListInspectorPanel(_scene, true);
	_displayListInspectorPanel.height = Starling.current.nativeStage.stageHeight;
	_inspectorLayer.addChild(_displayListInspectorPanel);
}
```
Feel free to checkout the demo for more usage examples.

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

- [Adobe AIR SDK](https://airsdk.harman.com) 33.1 or later (tested with 33.1 & 51.3)

## 🖇 Dependencies (included in `libs` folder)

- [Starling Framework](https://github.com/Gamua/Starling-Framework) 2.8, under the Simplified BSD License: see [libs/README.md](libs/README.md)
- [Feathers UI](https://github.com/feathersui/feathersui-starling) 4.1.1, under the Simplified BSD License: see [libs/README.md](libs/README.md)
- [AS3 Signals](https://github.com/robertpenner/as3-signals) 0.9, under the MIT License: see [libs/README.md](libs/README.md)

## 🧪 Tests

The [test](./test/) folder holds the automated tests of the library, run headless with the AIR SDK. See its README for the commands & the covered behavior.