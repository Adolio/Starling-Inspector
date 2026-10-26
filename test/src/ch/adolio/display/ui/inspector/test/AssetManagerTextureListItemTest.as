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

		private function createItem():AssetManagerTextureListItem
		{
			_selections = [];
			var item:AssetManagerTextureListItem = new AssetManagerTextureListItem(_texture, "texture");
			item.selected.add(function(selectedItem:AssetManagerTextureListItem, withDirectValidation:Boolean):void { _selections.push(withDirectValidation); });
			InspectorConfiguration.ROOT_LAYER.addChild(item);
			return item;
		}
	}
}
