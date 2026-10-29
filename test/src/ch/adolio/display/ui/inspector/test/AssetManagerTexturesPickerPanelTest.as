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
	import feathers.controls.Button;
	import feathers.controls.ScrollContainer;
	import feathers.controls.TextInput;
	import starling.assets.AssetManager;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.events.Event;
	import starling.textures.Texture;

	public class AssetManagerTexturesPickerPanelTest implements ITest
	{
		public function execute():void
		{
			var assetManager:AssetManager = new AssetManager();
			assetManager.verbose = false;

			// a picker is created for one selection: closing it by the user disposes it
			var picker:AssetManagerTexturesPickerPanel = new AssetManagerTexturesPickerPanel(assetManager, false);
			picker.textureSelected.add(function(texture:Texture, alias:String):void {});
			InspectorConfiguration.ROOT_LAYER.addChild(picker);

			try
			{
				Assert.isTrue(picker.title.indexOf("POT") == -1, "Title without power of two flag: " + picker.title);

				// closing without disposal keeps the picker, as for any panel
				picker.close();
				Assert.isNull(picker.parent, "Picker removed when closed");
				Assert.isFalse(picker.isDisposed, "Picker kept when closed without disposal");

				InspectorConfiguration.ROOT_LAYER.addChild(picker);
				findCloseButton(picker).dispatchEventWith(Event.TRIGGERED);
				Assert.isNull(picker.parent, "Picker removed by its close button");
				Assert.isTrue(picker.isDisposed, "Picker disposed by its close button");
				Assert.equalsInt(picker.textureSelected.numListeners, 0, "Picker listeners released");
			}
			finally
			{
				if (!picker.isDisposed)
					picker.removeFromParent(true);

				assetManager.purge();
			}

			testHeight();
		}

		private function testHeight():void
		{
			var assetManager:AssetManager = new AssetManager();
			assetManager.verbose = false;
			var picker:AssetManagerTexturesPickerPanel = new AssetManagerTexturesPickerPanel(assetManager, false);
			InspectorConfiguration.ROOT_LAYER.addChild(picker);
			try
			{
				// at the first opening & once made as small as possible, the list shows a row of items between the
				// filter & the buttons
				checkBodyLayout(picker, "on stage");
				picker.height = InspectorConfiguration.PANEL_MIN_HEIGHT;
				checkBodyLayout(picker, "at the smallest height");
			}
			finally
			{
				picker.close(true);
				assetManager.purge();
			}
		}

		private static function checkBodyLayout(picker:AssetManagerTexturesPickerPanel, context:String):void
		{
			var body:DisplayObjectContainer = picker.body;
			var filter:TextInput = findChildOfType(body, TextInput) as TextInput;
			var list:ScrollContainer = findChildOfType(body, ScrollContainer) as ScrollContainer;
			var selectButton:Button = findChildOfType(body, Button) as Button;

			Assert.isTrue(list.y >= filter.y + filter.height, "List below the filter " + context);
			Assert.isTrue(list.height >= InspectorConfiguration.TEXTURE_LIST_ITEM_SIZE + list.paddingTop + list.paddingBottom, "List showing a row of items " + context + ": " + list.height);
			Assert.isTrue(selectButton.y >= list.y + list.height, "Buttons below the list " + context);
			Assert.isTrue(selectButton.y + selectButton.height <= picker.computeBodyHeight() + 0.01, "Buttons within the panel " + context);
		}

		/** Finds the first direct child of a type. */
		private static function findChildOfType(container:DisplayObjectContainer, type:Class):DisplayObject
		{
			for (var i:int = 0; i < container.numChildren; i++)
			{
				if (container.getChildAt(i) is type)
					return container.getChildAt(i);
			}

			return null;
		}

		/** Finds the close button of the header of a panel. */
		private static function findCloseButton(container:DisplayObjectContainer):Button
		{
			for (var i:int = 0; i < container.numChildren; i++)
			{
				var child:DisplayObject = container.getChildAt(i);
				if (child is Button && (child as Button).label == "X")
					return child as Button;

				var found:Button = child is DisplayObjectContainer ? findCloseButton(child as DisplayObjectContainer) : null;
				if (found)
					return found;
			}

			return null;
		}
	}
}
