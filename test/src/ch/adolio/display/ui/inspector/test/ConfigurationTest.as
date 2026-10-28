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
	import ch.adolio.display.ui.inspector.entry.TextInputInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextureInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.InspectorPanel;
	import ch.adolio.display.ui.inspector.panel.TexturePreviewPanel;
	import ch.adolio.display.ui.inspector.panel.asset.AssetManagerTextureListItem;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import feathers.controls.Button;
	import feathers.controls.Label;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.display.Image;
	import starling.display.Quad;
	import starling.textures.Texture;

	/**
	 * Sizes & colors of the configuration followed by the components created afterwards.
	 */
	public class ConfigurationTest implements ITest
	{
		public function execute():void
		{
			var entryPaddingLeft:Number = InspectorConfiguration.ENTRY_PADDING_LEFT;
			var entryPaddingRight:Number = InspectorConfiguration.ENTRY_PADDING_RIGHT;
			var texturePreviewSize:Number = InspectorConfiguration.TEXTURE_ENTRY_PREVIEW_SIZE;
			var panelMinWidth:Number = InspectorConfiguration.PANEL_MIN_WIDTH;
			var panelMinHeight:Number = InspectorConfiguration.PANEL_MIN_HEIGHT;
			var closeButtonMaxWidth:Number = InspectorConfiguration.PANEL_CLOSE_BUTTON_MAX_WIDTH;
			var tabBarColor:uint = InspectorConfiguration.COLOR_TAB_BAR_BACKGROUND_COLOR;
			var listItemSize:Number = InspectorConfiguration.TEXTURE_LIST_ITEM_SIZE;
			var listItemPreviewSize:Number = InspectorConfiguration.TEXTURE_LIST_ITEM_PREVIEW_SIZE;
			var listItemColor:uint = InspectorConfiguration.COLOR_TEXTURE_LIST_ITEM_BACKGROUND_COLOR;
			var previewInfoColor:uint = InspectorConfiguration.COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_COLOR;
			var previewInfoAlpha:Number = InspectorConfiguration.COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_ALPHA;
			var previewInfoPadding:Number = InspectorConfiguration.TEXTURE_PREVIEW_INFO_PADDING;
			var valueLabelStyleName:String = InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_VALUE;
			try
			{
				testDefaults();
				testEntries();
				testPanels();
				testTextureListItem();
				testTexturePreview();
			}
			finally
			{
				InspectorConfiguration.ENTRY_PADDING_LEFT = entryPaddingLeft;
				InspectorConfiguration.ENTRY_PADDING_RIGHT = entryPaddingRight;
				InspectorConfiguration.TEXTURE_ENTRY_PREVIEW_SIZE = texturePreviewSize;
				InspectorConfiguration.PANEL_MIN_WIDTH = panelMinWidth;
				InspectorConfiguration.PANEL_MIN_HEIGHT = panelMinHeight;
				InspectorConfiguration.PANEL_CLOSE_BUTTON_MAX_WIDTH = closeButtonMaxWidth;
				InspectorConfiguration.COLOR_TAB_BAR_BACKGROUND_COLOR = tabBarColor;
				InspectorConfiguration.TEXTURE_LIST_ITEM_SIZE = listItemSize;
				InspectorConfiguration.TEXTURE_LIST_ITEM_PREVIEW_SIZE = listItemPreviewSize;
				InspectorConfiguration.COLOR_TEXTURE_LIST_ITEM_BACKGROUND_COLOR = listItemColor;
				InspectorConfiguration.COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_COLOR = previewInfoColor;
				InspectorConfiguration.COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_ALPHA = previewInfoAlpha;
				InspectorConfiguration.TEXTURE_PREVIEW_INFO_PADDING = previewInfoPadding;
				InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_VALUE = valueLabelStyleName;
			}
		}

		private function testDefaults():void
		{
			// the defaults keep the sizes & colors used before they could be configured
			Assert.equalsNumber(InspectorConfiguration.ENTRY_PADDING_LEFT, 8, 0, "Entry left padding");
			Assert.equalsNumber(InspectorConfiguration.ENTRY_PADDING_RIGHT, 8, 0, "Entry right padding");
			Assert.equalsNumber(InspectorConfiguration.TEXTURE_ENTRY_PREVIEW_SIZE, 24, 0, "Texture preview size");
			Assert.equalsNumber(InspectorConfiguration.PANEL_MIN_WIDTH, 64, 0, "Panel minimum width");
			Assert.equalsNumber(InspectorConfiguration.PANEL_MIN_HEIGHT, 64, 0, "Panel minimum height");
			Assert.equalsNumber(InspectorConfiguration.PANEL_CLOSE_BUTTON_MAX_WIDTH, 24, 0, "Close button maximum width");
			Assert.equalsInt(InspectorConfiguration.COLOR_TAB_BAR_BACKGROUND_COLOR, 0xaaaaaa, "Tab bar color");
			Assert.equalsNumber(InspectorConfiguration.TEXTURE_LIST_ITEM_SIZE, 144, 0, "Texture list item size");
			Assert.equalsNumber(InspectorConfiguration.TEXTURE_LIST_ITEM_PREVIEW_SIZE, 96, 0, "Texture list item preview size");
			Assert.equalsInt(InspectorConfiguration.COLOR_TEXTURE_LIST_ITEM_BACKGROUND_COLOR, 0xdddddd, "Texture list item color");
			Assert.equalsInt(InspectorConfiguration.COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_COLOR, 0xffffff, "Texture preview information color");
			Assert.equalsNumber(InspectorConfiguration.COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_ALPHA, 0.6, 0, "Texture preview information alpha");
			Assert.equalsNumber(InspectorConfiguration.TEXTURE_PREVIEW_INFO_PADDING, 4, 0, "Texture preview information padding");
		}

		private function testEntries():void
		{
			InspectorConfiguration.ENTRY_PADDING_LEFT = 20;
			InspectorConfiguration.ENTRY_PADDING_RIGHT = 30;
			var entry:TextInputInspectorEntry = new TextInputInspectorEntry("Text", function():String { return "text"; });
			entry.width = 300;
			Assert.equalsNumber(entry.titleLabel.x, 20, 0, "Title after the left padding");
			Assert.equalsNumber(entry.textInput.x + entry.textInput.width, 300 - 30, 0, "Input before the right padding");
			entry.dispose();

			InspectorConfiguration.TEXTURE_ENTRY_PREVIEW_SIZE = 32;
			var textureEntry:TextureInspectorEntry = new TextureInspectorEntry("Texture", null, function():Texture { return null; }, null);
			var preview:Image = findChild(textureEntry, function(child:DisplayObject):Boolean { return child is Image; }, false) as Image;
			Assert.equalsNumber(preview.width, 32, 0, "Texture preview width");
			Assert.equalsNumber(preview.height, 32, 0, "Texture preview height");
			Assert.equalsNumber(textureEntry.height, 32, 0, "Texture entry height");
			textureEntry.dispose();
		}

		private function testPanels():void
		{
			InspectorConfiguration.PANEL_MIN_WIDTH = 100;
			InspectorConfiguration.PANEL_MIN_HEIGHT = 120;
			InspectorConfiguration.PANEL_CLOSE_BUTTON_MAX_WIDTH = 40;
			var panel:InspectorPanel = new InspectorPanel();
			try
			{
				panel.width = 10;
				panel.height = 10;
				Assert.equalsNumber(panel.width, 100, 0, "Panel minimum width");
				Assert.equalsNumber(panel.height, 120, 0, "Panel minimum height");

				var closeButton:Button = findChild(panel, function(child:DisplayObject):Boolean { return child is Button && (child as Button).label == "X"; }) as Button;
				Assert.equalsNumber(closeButton.maxWidth, 40, 0, "Close button maximum width");
			}
			finally
			{
				panel.dispose();
			}

			InspectorConfiguration.COLOR_TAB_BAR_BACKGROUND_COLOR = 0x123456;
			var tabPanel:TestTabPanel = new TestTabPanel();
			Assert.equalsInt(tabPanel.tabBarBackground.color, 0x123456, "Tab bar color");
			tabPanel.dispose();
		}

		private function testTextureListItem():void
		{
			InspectorConfiguration.TEXTURE_LIST_ITEM_SIZE = 200;
			InspectorConfiguration.TEXTURE_LIST_ITEM_PREVIEW_SIZE = 50;
			InspectorConfiguration.COLOR_TEXTURE_LIST_ITEM_BACKGROUND_COLOR = 0x654321;
			var texture:Texture = Texture.fromColor(100, 80, 0xff0000);
			var item:AssetManagerTextureListItem = new AssetManagerTextureListItem(texture, "texture");
			try
			{
				var background:Quad = item.getChildAt(0) as Quad;
				Assert.equalsNumber(background.width, 200, 0, "Item size");
				Assert.equalsInt(background.color, 0x654321, "Item color");

				var preview:Image = findChild(item, function(child:DisplayObject):Boolean { return child is Image; }, false) as Image;
				Assert.equalsNumber(preview.width, 50, 0.01, "Preview limited in width");
				Assert.equalsNumber(preview.height, 40, 0.01, "Preview height kept in proportion");

				// the configured color is shown again once unselected
				item.isSelected = true;
				item.isSelected = false;
				Assert.equalsInt(background.color, 0x654321, "Item color once unselected");
			}
			finally
			{
				item.dispose();
				texture.dispose();
			}
		}

		private function testTexturePreview():void
		{
			InspectorConfiguration.COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_COLOR = 0x123456;
			InspectorConfiguration.COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_ALPHA = 0.3;
			InspectorConfiguration.TEXTURE_PREVIEW_INFO_PADDING = 10;
			InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_VALUE = "test-value-label";
			var texture:Texture = Texture.fromColor(8, 8, 0xff0000);
			var panel:TexturePreviewPanel = new TexturePreviewPanel(texture, "texture");
			try
			{
				// the content holds the image, the information background, then the information label
				var content:DisplayObjectContainer = panel.body.entries[0] as DisplayObjectContainer;
				var background:Quad = content.getChildAt(1) as Quad;
				Assert.equalsInt(background.color, 0x123456, "Texture information color");
				Assert.equalsNumber(background.alpha, 0.3, 0.001, "Texture information alpha");

				var label:Label = panel.textureInfoLabel;
				Assert.equalsNumber(label.x, 10, 0, "Texture information left padding");
				Assert.equalsNumber(label.y, 10, 0, "Texture information top padding");
				Assert.equalsNumber(background.width, label.width + 20, 0.01, "Texture information background width");
				Assert.equalsNumber(background.height, label.height + 20, 0.01, "Texture information background height");
				Assert.isTrue(label.styleName == "test-value-label", "Texture information style name: " + label.styleName);
			}
			finally
			{
				panel.dispose();
				texture.dispose();
			}
		}

		/** Finds a child matching a predicate, among the descendants or the direct children only. */
		private static function findChild(container:DisplayObjectContainer, predicate:Function, inDescendants:Boolean = true):DisplayObject
		{
			for (var i:int = 0; i < container.numChildren; i++)
			{
				var child:DisplayObject = container.getChildAt(i);
				if (predicate(child))
					return child;

				if (inDescendants && child is DisplayObjectContainer)
				{
					var found:DisplayObject = findChild(child as DisplayObjectContainer, predicate);
					if (found)
						return found;
				}
			}

			return null;
		}
	}
}

import ch.adolio.display.ui.inspector.panel.InspectorTabPanel;
import starling.display.Quad;

/** Tab panel exposing its tab bar background. */
class TestTabPanel extends InspectorTabPanel
{
	public function get tabBarBackground():Quad
	{
		return _tabBarBackground;
	}
}
