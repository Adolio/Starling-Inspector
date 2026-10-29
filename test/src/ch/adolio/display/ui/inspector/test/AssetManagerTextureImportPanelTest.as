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
	import ch.adolio.display.ui.inspector.panel.asset.AssetManagerTextureImportPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import starling.assets.AssetManager;
	import starling.textures.Texture;

	/**
	 * Importation of bitmaps as textures, without the file selection.
	 */
	public class AssetManagerTextureImportPanelTest implements ITest
	{
		private var _assetManager:AssetManager;
		private var _importedAliases:Array = [];

		public function execute():void
		{
			_assetManager = new AssetManager();
			_assetManager.verbose = false;

			try
			{
				testImport();
				testTakenAlias();
				testPowerOfTwo();
			}
			finally
			{
				_assetManager.purge();
			}
		}

		private function testImport():void
		{
			var panel:AssetManagerTextureImportPanel = createPanel(false);
			var bitmapData:BitmapData = new BitmapData(4, 4);
			try
			{
				Assert.isTrue(panel.importBitmap(new Bitmap(bitmapData), "bush"), "Bitmap imported");
				Assert.isNotNull(_assetManager.getTexture("bush"), "Texture registered under its alias");
				Assert.isTrue(_importedAliases.join() == "bush", "Importation notified: " + _importedAliases.join());
				Assert.isTrue(panel.importErrorMessage == "", "No error: " + panel.importErrorMessage);
				Assert.isNull(panel.parent, "Panel closed after importation");
				Assert.isTrue(panel.isDisposed, "Panel disposed after importation");
			}
			finally
			{
				if (!panel.isDisposed)
					panel.removeFromParent(true);

				bitmapData.dispose();
			}
		}

		private function testTakenAlias():void
		{
			var existingTexture:Texture = Texture.fromColor(4, 4, 0xff0000);
			_assetManager.addAsset("tree", existingTexture);

			var panel:AssetManagerTextureImportPanel = createPanel(false);
			var bitmapData:BitmapData = new BitmapData(4, 4);
			try
			{
				// the existing texture is kept, since registering another one under its alias would dispose it
				Assert.isFalse(panel.importBitmap(new Bitmap(bitmapData), "tree"), "Importation refused for a taken alias");
				Assert.isTrue(_assetManager.getTexture("tree") == existingTexture, "Existing texture kept");
				Assert.isTrue(panel.importErrorMessage.indexOf("tree") != -1, "Error naming the alias: " + panel.importErrorMessage);
				Assert.isTrue(_importedAliases.join() == "", "No importation notified: " + _importedAliases.join());
				Assert.isNotNull(panel.parent, "Panel kept open");
				Assert.isFalse(panel.isDisposed, "Panel kept usable");
			}
			finally
			{
				panel.removeFromParent(true);
				bitmapData.dispose();
			}
		}

		private function testPowerOfTwo():void
		{
			var panel:AssetManagerTextureImportPanel = createPanel(true);
			var bitmapData:BitmapData = new BitmapData(3, 4);
			try
			{
				Assert.isFalse(panel.importBitmap(new Bitmap(bitmapData), "odd"), "Importation refused for a size which is not a power of two");
				Assert.isNull(_assetManager.getTexture("odd"), "No texture registered");
				Assert.isTrue(panel.importErrorMessage.length > 0, "Error shown");
				Assert.isTrue(AssetManagerTextureImportPanel.isPowerOfTwo(64) && !AssetManagerTextureImportPanel.isPowerOfTwo(48), "Power of two check");
			}
			finally
			{
				panel.removeFromParent(true);
				bitmapData.dispose();
			}
		}

		private function createPanel(powerOfTwoOnly:Boolean):AssetManagerTextureImportPanel
		{
			_importedAliases.length = 0;
			var panel:AssetManagerTextureImportPanel = new AssetManagerTextureImportPanel(_assetManager, powerOfTwoOnly);
			panel.textureImported.add(function(texture:Texture, alias:String):void { _importedAliases.push(alias); });
			InspectorConfiguration.ROOT_LAYER.addChild(panel);
			return panel;
		}
	}
}
