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
	import ch.adolio.display.ui.inspector.panel.asset.AssetManagerTexturesPickerPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import starling.assets.AssetManager;
	import starling.textures.Texture;

	public class AssetManagerTexturesPickerPanelTest implements ITest
	{
		public function execute():void
		{
			var assetManager:AssetManager = new AssetManager();
			assetManager.verbose = false;

			// a picker is created for one selection: closing it disposes it
			var picker:AssetManagerTexturesPickerPanel = new AssetManagerTexturesPickerPanel(assetManager, false);
			picker.textureSelected.add(function(texture:Texture, alias:String):void {});
			InspectorConfiguration.ROOT_LAYER.addChild(picker);

			try
			{
				Assert.isTrue(picker.title.indexOf("POT") == -1, "Title without power of two flag: " + picker.title);

				picker.close();
				Assert.isNull(picker.parent, "Picker removed when closed");
				Assert.isTrue(picker.isDisposed, "Picker disposed when closed");
				Assert.equalsInt(picker.textureSelected.numListeners, 0, "Picker listeners released");
			}
			finally
			{
				if (!picker.isDisposed)
					picker.removeFromParent(true);

				assetManager.purge();
			}
		}
	}
}
