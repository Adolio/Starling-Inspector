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
	import ch.adolio.display.ui.inspector.panel.TexturePreviewPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import flash.geom.Rectangle;
	import starling.core.Starling;
	import starling.display.DisplayObjectContainer;
	import starling.display.Image;
	import starling.events.Event;
	import starling.textures.Texture;

	public class TextureInspectorEntryTest implements ITest
	{
		public function execute():void
		{
			testNoTexture();
			testPreviewPanel();
			testInspection();
		}

		private function testInspection():void
		{
			var texture:Texture = Texture.fromColor(4, 4, 0xff0000);
			var current:Texture = null;
			var inspected:Vector.<Texture> = new Vector.<Texture>();

			// the power of two flag stays the fifth parameter, as used by applications
			var plainEntry:TextureInspectorEntry = new TextureInspectorEntry("Plain", null, function():Texture { return texture; }, null, true);
			Assert.isTrue(plainEntry.forcePotTexture, "Power of two flag");
			plainEntry.dispose();

			var entry:TextureInspectorEntry = new TextureInspectorEntry("Texture", null,
				function():Texture { return current; },
				function(value:Texture):void { current = value; },
				false,
				function(value:Texture):void { inspected.push(value); });

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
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
