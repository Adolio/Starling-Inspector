// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.test
{
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.display.ui.inspector.entry.TextureInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.InspectorPanel;
	import ch.adolio.display.ui.inspector.panel.TexturePreviewPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import feathers.controls.Button;
	import flash.geom.Rectangle;
	import starling.assets.AssetManager;
	import starling.core.Starling;
	import starling.display.DisplayObjectContainer;
	import starling.display.Image;
	import starling.events.Event;
	import starling.textures.Texture;

	public class TextureInspectorEntryTest implements ITest
	{
		public function execute():void
		{
			testPreview();
			testAssetManager();
			testNoTexture();
			testPreviewPanel();
			testPreviewPanelPlacement();
			testInspection();
			testLayout();
		}

		private function testLayout():void
		{
			var texture:Texture = Texture.fromColor(4, 4, 0xff0000);
			var selectOnlyEntry:TextureInspectorEntry = new TextureInspectorEntry("Select only", null, function():Texture { return texture; }, null);
			var entry:TextureInspectorEntry = new TextureInspectorEntry("Inspectable", null, function():Texture { return texture; }, null, false, function(value:Texture):void {});
			try
			{
				// as the other entries: title, then the components filling the width up to the right padding
				for each (var width:Number in [300, 400, 180])
				{
					checkLayout(selectOnlyEntry, width);
					checkLayout(entry, width);
				}
			}
			finally
			{
				selectOnlyEntry.dispose();
				entry.dispose();
				texture.dispose();
			}
		}

		private static function checkLayout(entry:TextureInspectorEntry, width:Number):void
		{
			var padding:Number = InspectorConfiguration.COMPONENTS_PADDING;
			var context:String = " (" + entry.title + ", " + width + " px)";
			entry.width = width;

			Assert.equalsNumber(entry.titleLabel.x, InspectorConfiguration.ENTRY_PADDING_LEFT, 0.01, "Title after the left padding" + context);
			Assert.equalsNumber(entry.titleLabel.width, entry.getLabelWidth(), 0.01, "Title width" + context);

			// the preview keeps its size
			var preview:Image = findPreview(entry);
			Assert.equalsNumber(preview.x, entry.titleLabel.x + entry.titleLabel.width + padding, 0.01, "Preview after the title" + context);
			Assert.equalsNumber(preview.width, InspectorConfiguration.TEXTURE_ENTRY_PREVIEW_SIZE, 0.01, "Preview size" + context);

			// the buttons share the rest equally
			var selectButton:Button = entry.loadFromAssetManagerButton;
			Assert.equalsNumber(selectButton.x, preview.x + preview.width + padding, 0.01, "Select button after the preview" + context);

			var lastButton:Button = selectButton;
			if (entry.inspectButton.visible)
			{
				Assert.equalsNumber(entry.inspectButton.x, selectButton.x + selectButton.width + padding, 0.01, "Inspect button after the select button" + context);
				Assert.equalsNumber(entry.inspectButton.width, selectButton.width, 0.01, "Buttons of the same width" + context);
				lastButton = entry.inspectButton;
			}

			Assert.equalsNumber(lastButton.x + lastButton.width, width - InspectorConfiguration.ENTRY_PADDING_RIGHT, 0.01, "Buttons filling the width up to the right padding" + context);
		}

		private function testInspection():void
		{
			var texture:Texture = Texture.fromColor(4, 4, 0xff0000);
			var current:Texture = null;
			var inspected:Vector.<Texture> = new Vector.<Texture>();

			// no inspection without request function, the power of two flag staying the fifth parameter
			var plainEntry:TextureInspectorEntry = new TextureInspectorEntry("Plain", null, function():Texture { return texture; }, null, true);
			Assert.isFalse(plainEntry.inspectButton.visible, "No inspect button without request function");
			Assert.isTrue(plainEntry.forcePotTexture, "Power of two flag");
			plainEntry.dispose();

			var entry:TextureInspectorEntry = new TextureInspectorEntry("Texture", null,
				function():Texture { return current; },
				function(value:Texture):void { current = value; },
				false,
				function(value:Texture):void { inspected.push(value); });
			entry.width = 300;

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				// shown with a request function, enabled only with a texture
				Assert.isTrue(entry.inspectButton.visible, "Inspect button with a request function");
				Assert.isFalse(entry.inspectButton.isEnabled, "Inspect button disabled without texture");
				Assert.isTrue(entry.inspectButton.x + entry.inspectButton.width <= entry.width - InspectorConfiguration.ENTRY_PADDING_RIGHT, "Inspect button within the entry: " + (entry.inspectButton.x + entry.inspectButton.width));

				// a texture set afterwards can be inspected
				current = texture;
				entry.refresh();
				Assert.isTrue(entry.inspectButton.isEnabled, "Inspect button enabled once a texture is set");
				entry.inspectButton.dispatchEventWith(Event.TRIGGERED);
				Assert.isTrue(inspected.length == 1 && inspected[0] == texture, "Inspection of the texture requested");

				// a cleared texture cannot
				current = null;
				entry.refresh();
				Assert.isFalse(entry.inspectButton.isEnabled, "Inspect button disabled once the texture is cleared");
				entry.inspectButton.dispatchEventWith(Event.TRIGGERED);
				Assert.equalsInt(inspected.length, 1, "No inspection requested without texture");
			}
			finally
			{
				entry.removeFromParent(true);
				texture.dispose();
			}
		}

		private function testPreview():void
		{
			var firstTexture:Texture = Texture.fromColor(4, 4, 0xff0000);
			var secondTexture:Texture = Texture.fromColor(8, 8, 0x00ff00);
			var texture:Texture = firstTexture;
			var entry:TextureInspectorEntry = new TextureInspectorEntry("Texture", null,
				function():Texture { return texture; },
				function(value:Texture):void { texture = value; });

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				Assert.isTrue(entry.title == "Texture", "Title: " + entry.title);
				Assert.isTrue(findPreview(entry).texture == firstTexture, "Preview of the texture");
				Assert.isTrue(findPreview(entry).useHandCursor, "Hand cursor over a texture preview");

				// refresh reads the texture again
				texture = secondTexture;
				entry.refresh();
				Assert.isTrue(findPreview(entry).texture == secondTexture, "Preview of the refreshed texture");

				// no texture
				texture = null;
				entry.refresh();
				Assert.isNull(findPreview(entry).texture, "Preview without texture");
				Assert.isFalse(findPreview(entry).useHandCursor, "No hand cursor without texture");

				// no selection without an asset manager
				Assert.isFalse(entry.loadFromAssetManagerButton.isEnabled, "Selection disabled without asset manager");
				Assert.isNull(entry.textureAlias, "No alias without asset manager");
			}
			finally
			{
				entry.removeFromParent(true);
				firstTexture.dispose();
				secondTexture.dispose();
			}
		}

		private function testAssetManager():void
		{
			var assetManager:AssetManager = new AssetManager();
			assetManager.verbose = false;
			var texture:Texture = Texture.fromColor(4, 4, 0x0000ff);
			assetManager.addAsset("blue", texture);

			var entry:TextureInspectorEntry = new TextureInspectorEntry("Texture", assetManager,
				function():Texture { return texture; },
				function(value:Texture):void { texture = value; });

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				Assert.isTrue(entry.loadFromAssetManagerButton.isEnabled, "Selection enabled with an asset manager & a setter");
				Assert.isTrue(entry.textureAlias == "blue", "Alias from the asset manager: " + entry.textureAlias);
				Assert.isTrue(entry.getTextureAlias(null) == null, "No alias for no texture");
			}
			finally
			{
				entry.removeFromParent(true);
				assetManager.purge();
			}

			// read-only
			var readOnlyEntry:TextureInspectorEntry = new TextureInspectorEntry("Read-only", assetManager, function():Texture { return null; }, null);
			Assert.isFalse(readOnlyEntry.loadFromAssetManagerButton.isEnabled, "Selection disabled without setter");
			readOnlyEntry.dispose();
		}

		private function testNoTexture():void
		{
			// entries without texture use no GPU memory
			var gpuMemory:Number = Starling.current.context.totalGPUMemory;
			for (var i:int = 0; i < 10; i++)
			{
				var entry:TextureInspectorEntry = new TextureInspectorEntry("No texture", null, function():Texture { return null; }, null);
				InspectorConfiguration.ROOT_LAYER.addChild(entry);
				entry.removeFromParent(true);
			}

			Assert.equalsNumber(Starling.current.context.totalGPUMemory, gpuMemory, 0, "GPU memory after entries without texture");
		}

		private function testPreviewPanel():void
		{
			var firstTexture:Texture = Texture.fromColor(4, 4, 0xff0000);
			var secondTexture:Texture = Texture.fromColor(8, 8, 0x00ff00);
			var texture:Texture = firstTexture;
			var entry:TextureInspectorEntry = new TextureInspectorEntry("Texture", null,
				function():Texture { return texture; },
				function(value:Texture):void { texture = value; });
			entry.width = 300;

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			var isEntryDisposed:Boolean = false;
			var firstPanel:TexturePreviewPanel;
			var secondPanel:TexturePreviewPanel;
			try
			{
				var preview:Image = findPreview(entry);
				var previewBounds:Rectangle = preview.getBounds(preview.stage);
				var centerX:Number = previewBounds.x + previewBounds.width * 0.5;
				var centerY:Number = previewBounds.y + previewBounds.height * 0.5;

				// a touch moving away from the preview opens nothing
				TouchSimulator.drag(preview, centerX, centerY, previewBounds.right + 50, centerY);
				Assert.isNull(entry.texturePreviewPanel, "No preview panel opened by a touch moving away");

				// a tap opens the preview of the texture
				TouchSimulator.tap(preview, centerX, centerY);
				firstPanel = entry.texturePreviewPanel;
				Assert.isNotNull(firstPanel, "Preview panel opened by a tap");
				Assert.isTrue(firstPanel.parent == InspectorConfiguration.ROOT_LAYER, "Preview panel shown in the root layer");
				Assert.isTrue(firstPanel.texture == firstTexture, "Preview panel showing the texture");

				// the open preview follows the texture
				texture = secondTexture;
				entry.refresh();
				Assert.isTrue(firstPanel.texture == secondTexture, "Preview panel following the refreshed texture");

				// a closed preview is shown again with the current texture
				firstPanel.close();
				Assert.isTrue(firstPanel.parent == null && !firstPanel.isDisposed, "Preview panel removed & kept when closed");
				texture = firstTexture;
				entry.refresh();
				TouchSimulator.tap(preview, centerX, centerY);
				Assert.isTrue(entry.texturePreviewPanel == firstPanel, "Preview panel shown again by a tap");
				Assert.isTrue(firstPanel.parent == InspectorConfiguration.ROOT_LAYER, "Preview panel shown again in the root layer");
				Assert.isTrue(firstPanel.texture == firstTexture, "Preview panel shown again with the current texture");

				// the preview is disposed without texture, & no preview opens without texture
				texture = null;
				entry.refresh();
				Assert.isTrue(firstPanel.isDisposed && firstPanel.parent == null, "Preview panel disposed without texture");
				Assert.isNull(entry.texturePreviewPanel, "No preview panel once disposed");
				TouchSimulator.tap(preview, centerX, centerY);
				Assert.isNull(entry.texturePreviewPanel, "No preview panel opened without texture");

				// a tap opens a new preview, disposed with the entry
				texture = secondTexture;
				entry.refresh();
				TouchSimulator.tap(preview, centerX, centerY);
				secondPanel = entry.texturePreviewPanel;
				Assert.isTrue(secondPanel != null && secondPanel != firstPanel, "New preview panel opened by a tap");
				Assert.isTrue(secondPanel.texture == secondTexture, "New preview panel showing the current texture");
				entry.removeFromParent(true);
				isEntryDisposed = true;
				Assert.isTrue(secondPanel.isDisposed && secondPanel.parent == null, "Preview panel disposed with the entry");
			}
			finally
			{
				closePanel(firstPanel);
				closePanel(secondPanel);
				if (!isEntryDisposed)
					entry.removeFromParent(true);

				firstTexture.dispose();
				secondTexture.dispose();
			}
		}

		private function testPreviewPanelPlacement():void
		{
			var texture:Texture = Texture.fromColor(64, 4, 0xff0000);
			var panel:InspectorPanel = new InspectorPanel();
			var entry:TextureInspectorEntry = new TextureInspectorEntry("Texture", null, function():Texture { return texture; }, null);
			panel.addEntry(entry);
			panel.y = 20;

			InspectorConfiguration.ROOT_LAYER.addChild(panel);
			var previewPanel:TexturePreviewPanel;
			try
			{
				var preview:Image = findPreview(entry);
				var previewBounds:Rectangle = preview.getBounds(preview.stage);
				var centerX:Number = previewBounds.x + previewBounds.width * 0.5;
				var centerY:Number = previewBounds.y + previewBounds.height * 0.5;

				// the preview opens aside the panel of the entry
				TouchSimulator.tap(preview, centerX, centerY);
				previewPanel = entry.texturePreviewPanel;
				Assert.equalsNumber(previewPanel.x, panel.x + panel.width + InspectorConfiguration.COMPONENTS_PADDING, 0.01, "Preview panel aside the panel");
				Assert.equalsNumber(previewPanel.y, panel.y, 0.01, "Preview panel at the height of the panel");

				// an open preview is brought in front where it is
				previewPanel.x = 10;
				InspectorConfiguration.ROOT_LAYER.addChild(panel);
				TouchSimulator.tap(preview, centerX, centerY);
				Assert.equalsNumber(previewPanel.x, 10, 0.01, "Open preview panel left where it is");
				Assert.isTrue(InspectorConfiguration.ROOT_LAYER.getChildIndex(previewPanel) == InspectorConfiguration.ROOT_LAYER.numChildren - 1, "Open preview panel brought in front");

				// a closed preview opens aside the panel again
				previewPanel.close();
				TouchSimulator.tap(preview, centerX, centerY);
				Assert.equalsNumber(previewPanel.x, panel.x + panel.width + InspectorConfiguration.COMPONENTS_PADDING, 0.01, "Preview panel aside the panel again");
			}
			finally
			{
				panel.removeFromParent(true);
				closePanel(previewPanel);
				texture.dispose();
			}
		}

		private static function closePanel(panel:TexturePreviewPanel):void
		{
			if (panel && !panel.isDisposed)
				panel.removeFromParent(true);
		}

		private static function findPreview(container:DisplayObjectContainer):Image
		{
			for (var i:int = 0; i < container.numChildren; i++)
			{
				if (container.getChildAt(i) is Image)
					return container.getChildAt(i) as Image;
			}

			throw new Error("No preview image.");
		}
	}
}
