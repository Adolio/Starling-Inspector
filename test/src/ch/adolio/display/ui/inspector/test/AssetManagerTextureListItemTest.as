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
	import ch.adolio.display.ui.inspector.panel.asset.AssetManagerTextureListItem;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import feathers.controls.Label;
	import feathers.skins.IStyleProvider;
	import starling.display.Sprite;
	import starling.events.Touch;
	import starling.events.TouchPhase;
	import starling.textures.Texture;

	public class AssetManagerTextureListItemTest implements ITest
	{
		private var _texture:Texture;
		private var _selections:Array;

		public function execute():void
		{
			_texture = Texture.fromColor(4, 4, 0xff0000);
			try
			{
				testTap();
				testDoubleTap();
				testHover();
				testTouchesElsewhere();
				testFontStyles();
				testWithoutTheme();
			}
			finally
			{
				_texture.dispose();
			}
		}

		private function testTap():void
		{
			var item:AssetManagerTextureListItem = createItem();
			try
			{
				TouchSimulator.tap(item, 10, 10);
				Assert.isTrue(item.isSelected, "Item selected by a tap");
				Assert.isTrue(_selections.join() == "false", "Selection without direct validation: " + _selections.join());
			}
			finally
			{
				item.removeFromParent(true);
			}
		}

		private function testDoubleTap():void
		{
			var item:AssetManagerTextureListItem = createItem();
			try
			{
				TouchSimulator.tap(item, 10, 10, null, 1);
				TouchSimulator.tap(item, 10, 10, null, 2);
				Assert.isTrue(item.isSelected, "Item selected by a double tap");
				Assert.isTrue(_selections.join() == "false,true", "Direct validation once at the end of the second tap: " + _selections.join());
			}
			finally
			{
				item.removeFromParent(true);
			}
		}

		private function testHover():void
		{
			var item:AssetManagerTextureListItem = createItem();
			try
			{
				// a mouse hovering the item after a double tap elsewhere keeps its tap count
				TouchSimulator.touch(item, TouchPhase.HOVER, 10, 10, null, 2);
				TouchSimulator.touch(item, TouchPhase.MOVED, 10, 10, null, 2);
				Assert.isFalse(item.isSelected, "Item not selected by a hover or a move");
				Assert.equalsInt(_selections.length, 0, "No selection by a hover or a move");
			}
			finally
			{
				item.removeFromParent(true);
			}
		}

		private function testTouchesElsewhere():void
		{
			var item:AssetManagerTextureListItem = createItem();
			try
			{
				// another finger lifted elsewhere while the mouse hovers the item
				var elsewhere:Sprite = new Sprite();
				var otherTouches:Vector.<Touch> = Vector.<Touch>([TouchSimulator.createTouch(1, elsewhere, TouchPhase.ENDED, 900, 700, 2)]);
				TouchSimulator.touch(item, TouchPhase.HOVER, 10, 10, otherTouches);
				Assert.isFalse(item.isSelected, "Item not selected by a touch elsewhere");
				Assert.equalsInt(_selections.length, 0, "No selection by a touch elsewhere");
			}
			finally
			{
				item.removeFromParent(true);
			}
		}

		private function testFontStyles():void
		{
			var referenceLabel:Label = createValueLabel();
			var items:Vector.<AssetManagerTextureListItem> = new Vector.<AssetManagerTextureListItem>();
			try
			{
				for (var i:int = 0; i < 3; i++)
					items.push(createItem());

				// every item has the same properties text size, the labels of the theme keep theirs
				var firstSize:Number = findPropertiesLabel(items[0]).fontStyles.size;
				Assert.equalsNumber(findPropertiesLabel(items[2]).fontStyles.size, firstSize, 0.001, "Same properties text size for every item");
				Assert.isTrue(firstSize < referenceLabel.fontStyles.size, "Smaller properties text: " + firstSize + " for " + referenceLabel.fontStyles.size);

				var label:Label = createValueLabel();
				Assert.equalsNumber(label.fontStyles.size, referenceLabel.fontStyles.size, 0.001, "Theme text size kept");
				Assert.isTrue(label.fontStyles.horizontalAlign == referenceLabel.fontStyles.horizontalAlign, "Theme text alignment kept: " + label.fontStyles.horizontalAlign);
				label.dispose();
			}
			finally
			{
				releaseItems(items);
				referenceLabel.dispose();
			}
		}

		private function testWithoutTheme():void
		{
			var styleProvider:IStyleProvider = Label.globalStyleProvider;
			Label.globalStyleProvider = null;
			try
			{
				// an item can be created without font styles from a theme, its labels keeping the default styles
				var item:AssetManagerTextureListItem = new AssetManagerTextureListItem(_texture, "texture");
				Assert.isNull(findPropertiesLabel(item).fontStyles, "Properties text with the default styles");
				item.dispose();
			}
			finally
			{
				Label.globalStyleProvider = styleProvider;
			}
		}

		private function createItem():AssetManagerTextureListItem
		{
			_selections = [];
			var item:AssetManagerTextureListItem = new AssetManagerTextureListItem(_texture, "texture");
			item.selected.add(function(selectedItem:AssetManagerTextureListItem, withDirectValidation:Boolean):void { _selections.push(withDirectValidation); });
			InspectorConfiguration.ROOT_LAYER.addChild(item);
			return item;
		}

		private static function releaseItems(items:Vector.<AssetManagerTextureListItem>):void
		{
			for each (var item:AssetManagerTextureListItem in items)
				item.removeFromParent(true);
		}

		private static function createValueLabel():Label
		{
			var label:Label = new Label();
			label.styleName = InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_VALUE;
			label.validate();
			return label;
		}

		private static function findPropertiesLabel(item:AssetManagerTextureListItem):Label
		{
			// the properties label is the first label of the item, the alias label being the last
			for (var i:int = 0; i < item.numChildren; i++)
			{
				if (item.getChildAt(i) is Label)
					return item.getChildAt(i) as Label;
			}

			throw new Error("No properties label.");
		}
	}
}
