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
	import ch.adolio.display.ui.inspector.panel.TexturePreviewPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import flash.geom.Rectangle;
	import flash.ui.Mouse;
	import starling.display.DisplayObject;
	import starling.display.Image;
	import starling.events.Touch;
	import starling.events.TouchEvent;
	import starling.events.TouchPhase;
	import starling.textures.Texture;

	public class TexturePreviewPanelTest implements ITest
	{
		// padding of the body around the preview
		private static const PADDING:Number = InspectorConfiguration.COMPONENTS_PADDING * 2;

		public function execute():void
		{
			testHeightFromContent();
			testSetSize();
			testTextureInfo();
			testTextureInfoOnHover();
		}

		private function testTextureInfoOnHover():void
		{
			// a wide texture, shorter than the information
			var texture:Texture = Texture.fromColor(64, 4, 0xff0000);
			var panel:TexturePreviewPanel = new TexturePreviewPanel(texture, "texture");
			panel.width = 150;

			InspectorConfiguration.ROOT_LAYER.addChild(panel);
			try
			{
				var image:Image = panel.image;
				Assert.isTrue(image.height < panel.textureInfoLabel.height, "Image shorter than the information");
				var imageBounds:Rectangle = image.getBounds(image.stage);
				var centerX:Number = imageBounds.x + imageBounds.width * 0.5;
				var centerY:Number = imageBounds.y + imageBounds.height * 0.5;
				var contentHeight:Number = findContent(panel).height;

				// the whole texture is seen until the cursor hovers it
				Assert.isFalse(panel.textureInfoLabel.visible, "Information hidden by default");

				TouchSimulator.touch(image, TouchPhase.HOVER, centerX, centerY);
				Assert.isTrue(panel.textureInfoLabel.visible, "Information shown while hovering the texture");
				Assert.equalsNumber(findContent(panel).height, contentHeight, 0.01, "Content size kept when the information shows");

				// the cursor leaving the texture, Starling notifies the texture with a touch of another target
				var otherTouches:Vector.<Touch> = new <Touch>[TouchSimulator.createTouch(0, panel.textureInfoLabel.stage, TouchPhase.HOVER, 0, 0)];
				image.dispatchEvent(new TouchEvent(TouchEvent.TOUCH, otherTouches));
				Assert.isFalse(panel.textureInfoLabel.visible, "Information hidden once the cursor leaves the texture");

				// pressed, then dragged away
				TouchSimulator.touch(image, TouchPhase.BEGAN, centerX, centerY);
				Assert.isTrue(panel.textureInfoLabel.visible, "Information shown while pressing the texture");
				TouchSimulator.touch(image, TouchPhase.MOVED, imageBounds.right + 50, centerY);
				Assert.isFalse(panel.textureInfoLabel.visible, "Information hidden once dragged away from the texture");

				// released over the texture: still hovered by a mouse cursor, left by a lifted finger
				TouchSimulator.touch(image, TouchPhase.BEGAN, centerX, centerY);
				TouchSimulator.touch(image, TouchPhase.ENDED, centerX, centerY);
				Assert.isTrue(panel.textureInfoLabel.visible == Mouse.supportsCursor, "Information after a release over the texture, cursor: " + Mouse.supportsCursor);

				// hidden again when the panel is shown again
				TouchSimulator.touch(image, TouchPhase.HOVER, centerX, centerY);
				panel.close();
				InspectorConfiguration.ROOT_LAYER.addChild(panel);
				Assert.isFalse(panel.textureInfoLabel.visible, "Information hidden when shown again");
			}
			finally
			{
				panel.removeFromParent(true);
				texture.dispose();
			}
		}

		private function testTextureInfo():void
		{
			var texture:Texture = Texture.fromColor(8, 8, 0xff0000);
			var subTexture:Texture = Texture.fromTexture(texture, new Rectangle(0, 0, 10 / 3, 2));
			var panel:TexturePreviewPanel = new TexturePreviewPanel(subTexture, "sub");
			try
			{
				// sizes rounded to one decimal, as in the texture picker
				var info:String = panel.textureInfoLabel.text;
				Assert.isTrue(info.indexOf("Alias: sub\n") == 0, "Alias: " + info);
				Assert.isTrue(info.indexOf("\nSize: 3.3x2\n") != -1, "Size: " + info);
				Assert.isTrue(info.indexOf("\nNative size: 3.3x2\n") != -1, "Native size: " + info);
				Assert.isTrue(info.indexOf("\nFrame size: 3.3x2\n") != -1, "Frame size: " + info);

				// no alias
				panel.setTexture(texture, null);
				Assert.isTrue(panel.textureInfoLabel.text.indexOf("Alias: N/A\n") == 0, "No alias: " + panel.textureInfoLabel.text);
			}
			finally
			{
				panel.dispose();
				subTexture.dispose();
				texture.dispose();
			}
		}

		private function testHeightFromContent():void
		{
			var squareTexture:Texture = Texture.fromColor(64, 64, 0xff0000);
			var wideTexture:Texture = Texture.fromColor(64, 16, 0x00ff00);
			var panel:TexturePreviewPanel = new TexturePreviewPanel(squareTexture, "square");
			panel.width = 150;

			InspectorConfiguration.ROOT_LAYER.addChild(panel);
			try
			{
				// the preview fills the width of the body & the panel height follows it
				Assert.equalsNumber(panel.image.width, 150 - PADDING, 0.01, "Preview width fitting the body");
				Assert.equalsNumber(panel.image.height, 150 - PADDING, 0.01, "Preview height keeping the ratio");
				Assert.equalsNumber(panel.computeBodyHeight(), findContent(panel).height + PADDING, 0.01, "Panel height following the preview");

				// the preview follows the width
				panel.width = 120;
				Assert.equalsNumber(panel.image.width, 120 - PADDING, 0.01, "Preview width following the panel width");
				Assert.equalsNumber(panel.computeBodyHeight(), findContent(panel).height + PADDING, 0.01, "Panel height following the narrower preview");

				// the preview follows the texture
				panel.setTexture(wideTexture, "wide");
				Assert.isTrue(panel.texture == wideTexture, "Texture changed");
				Assert.equalsNumber(panel.image.width, 120 - PADDING, 0.01, "Preview width of the new texture");
				Assert.equalsNumber(panel.image.height, (120 - PADDING) / 4, 0.01, "Preview height of the new texture ratio");
				Assert.equalsNumber(panel.computeBodyHeight(), findContent(panel).height + PADDING, 0.01, "Panel height following the new texture");
			}
			finally
			{
				panel.removeFromParent(true);
				squareTexture.dispose();
				wideTexture.dispose();
			}
		}

		private function testSetSize():void
		{
			var texture:Texture = Texture.fromColor(64, 32, 0xff0000);
			var panel:TexturePreviewPanel = new TexturePreviewPanel(texture, null);
			panel.width = 150;

			InspectorConfiguration.ROOT_LAYER.addChild(panel);
			try
			{
				// the preview fits within the body of a set height
				panel.height = 120;
				var availableHeight:Number = panel.computeBodyHeight() - PADDING;
				Assert.equalsNumber(panel.image.height, availableHeight, 0.01, "Preview height fitting the body");
				Assert.equalsNumber(panel.image.width, availableHeight * 2, 0.01, "Preview width keeping the ratio");

				// then fits the width, the set height being kept
				panel.width = 100;
				Assert.equalsNumber(panel.height, 120, 0, "Set height kept");
				Assert.equalsNumber(panel.image.width, 100 - PADDING, 0.01, "Preview width fitting the body");
				Assert.equalsNumber(panel.image.height, (100 - PADDING) / 2, 0.01, "Preview height keeping the ratio");
			}
			finally
			{
				panel.removeFromParent(true);
				texture.dispose();
			}
		}

		/** The content of the panel, holding the preview & the texture information. */
		private static function findContent(panel:TexturePreviewPanel):DisplayObject
		{
			return panel.body.entries[0];
		}
	}
}
