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
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import starling.assets.AssetManager;
	import starling.core.Starling;
	import starling.display.DisplayObjectContainer;
	import starling.display.Image;
	import starling.textures.Texture;

	public class TextureInspectorEntryTest implements ITest
	{
		public function execute():void
		{
			testPreview();
			testAssetManager();
			testNoTexture();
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

				// refresh reads the texture again
				texture = secondTexture;
				entry.refresh();
				Assert.isTrue(findPreview(entry).texture == secondTexture, "Preview of the refreshed texture");

				// no texture
				texture = null;
				entry.refresh();
				Assert.isNull(findPreview(entry).texture, "Preview without texture");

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
