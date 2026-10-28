// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.panel
{
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.utils.InspectionUtils;
	import feathers.controls.Label;
	import flash.geom.Point;
	import flash.ui.Mouse;
	import starling.display.Image;
	import starling.display.Quad;
	import starling.display.Sprite;
	import starling.events.Touch;
	import starling.events.TouchEvent;
	import starling.events.TouchPhase;
	import starling.textures.Texture;

	/**
	 * Preview of a texture, fitting the panel, with the information of the texture shown over it while the cursor
	 * hovers the texture (or a finger presses it), so that the whole texture is seen otherwise.
	 *
	 * <p>The texture is not disposed with the panel.</p>
	 */
	public class TexturePreviewPanel extends InspectorPanel
	{
		private var _texture:Texture;
		private var _alias:String;

		private var _image:Image;
		private var _textureInfoBackground:Quad;
		private var _textureInfoLabel:Label;
		private var _textureInfoPadding:Number = InspectorConfiguration.TEXTURE_PREVIEW_INFO_PADDING;

		private static var _touchLocation:Point = new Point();

		/**
		 * Creates a panel previewing a texture.
		 *
		 * @param texture The texture to preview
		 * @param alias The name of the texture, <code>null</code> when it has none
		 */
		public function TexturePreviewPanel(texture:Texture, alias:String)
		{
			super(true, true, false);

			// setup title
			title = "Texture Preview";

			var entry:Sprite = new ContentSizedSprite();

			// the image is hovered to show the information, which lets the touches through
			_image = new Image(texture);
			entry.addChild(_image);

			_textureInfoBackground = new Quad(1, 1, InspectorConfiguration.COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_COLOR);
			_textureInfoBackground.alpha = InspectorConfiguration.COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_ALPHA;
			_textureInfoBackground.touchable = false;
			entry.addChild(_textureInfoBackground);

			_textureInfoLabel = new Label();
			_textureInfoLabel.styleName = InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_VALUE;
			_textureInfoLabel.touchable = false;
			_textureInfoLabel.x = _textureInfoPadding;
			_textureInfoLabel.y = _textureInfoPadding;
			entry.addChild(_textureInfoLabel);

			addEntry(entry);

			showTextureInfo(false);
			setTexture(texture, alias);
		}

		//---------------------------------------------------------------------
		//-- Event handlers
		//---------------------------------------------------------------------

		override protected function registerToEvents():void
		{
			super.registerToEvents();

			_image.addEventListener(TouchEvent.TOUCH, onImageTouched);
		}

		override protected function unregisterFromEvents():void
		{
			super.unregisterFromEvents();

			_image.removeEventListener(TouchEvent.TOUCH, onImageTouched);

			// hidden until hovered again
			showTextureInfo(false);
		}

		private function onImageTouched(e:TouchEvent):void
		{
			// over the image while hovered, pressed or dragged on it, a touch of another target meaning it was left
			var touch:Touch = e.getTouch(_image);
			var isOver:Boolean = touch != null && _image.hitTest(touch.getLocation(_image, _touchLocation)) != null;

			// a released mouse button keeps hovering the image, unlike a lifted finger
			if (isOver && touch.phase == TouchPhase.ENDED)
				isOver = Mouse.supportsCursor;

			showTextureInfo(isOver);
		}

		private function showTextureInfo(value:Boolean):void
		{
			_textureInfoBackground.visible = value;
			_textureInfoLabel.visible = value;
		}

		/** The previewed texture. */
		public function get texture():Texture
		{
			return _texture;
		}

		/** The image showing the texture. */
		public function get image():Image
		{
			return _image;
		}

		/** The label showing the information of the texture. */
		public function get textureInfoLabel():Label
		{
			return _textureInfoLabel;
		}

		/**
		 * Previews another texture, keeping the size of the panel unless its height follows the content.
		 *
		 * @param texture The texture to preview
		 * @param alias The name of the texture, <code>null</code> when it has none
		 */
		public function setTexture(texture:Texture, alias:String):void
		{
			if (texture == _texture && alias == _alias)
				return;

			_texture = texture;
			_alias = alias;

			// image of the texture size, fitted afterwards
			_image.texture = texture;
			_image.readjustSize();

			// texture information, sizes formatted as in the texture picker
			var textureInfo:String = "Alias: " + (alias ? alias : "N/A");
			textureInfo += "\nSize: " + formatSize(texture.width, texture.height);
			textureInfo += "\nNative size: " + formatSize(texture.nativeWidth, texture.nativeHeight);
			textureInfo += "\nFrame size: " + formatSize(texture.frameWidth, texture.frameHeight);
			textureInfo += "\nFormat: " + texture.format;
			textureInfo += "\nScale: " + texture.scale;
			textureInfo += "\nMip mapping? " + texture.mipMapping;
			textureInfo += "\nPremultiplied alpha? " + texture.premultipliedAlpha;
			_textureInfoLabel.text = textureInfo;
			_textureInfoLabel.validate();

			_textureInfoBackground.width = _textureInfoLabel.width + _textureInfoPadding * 2;
			_textureInfoBackground.height = _textureInfoLabel.height + _textureInfoPadding * 2;

			setupPreviewSize();
		}

		private static function formatSize(width:Number, height:Number):String
		{
			return InspectionUtils.formatNumber(width, 1) + "x" + InspectionUtils.formatNumber(height, 1);
		}

		//---------------------------------------------------------------------
		//-- Size management
		//---------------------------------------------------------------------

		/** Fits the image to the panel, the height of the panel following the image when it follows the content. */
		private function setupPreviewSize():void
		{
			if (_isHeightFromContent)
				setupHeightFromContent();
			else
				fitImage(false);
		}

		/** Fits the image within the body, without its padding, or to its width only. */
		private function fitImage(widthOnly:Boolean):void
		{
			// padding of the default body around its entries
			var padding:Number = InspectorConfiguration.COMPONENTS_PADDING * 2;
			var availableWidth:Number = Math.max(computeBodyWidth() - padding, 1);
			var availableHeight:Number = widthOnly ? Number.POSITIVE_INFINITY : Math.max(computeBodyHeight() - padding, 1);
			InspectionUtils.fitTo(_image, availableWidth, availableHeight);
		}

		/** The content height of the image fitting the width. */
		override protected function computeContentHeight():Number
		{
			if (_image)
				fitImage(true);

			return super.computeContentHeight();
		}

		override public function set width(value:Number):void
		{
			super.width = value;

			// the image is created after the first size setup
			if (_image)
				setupPreviewSize();
		}

		override public function set height(value:Number):void
		{
			super.height = value;

			if (_image)
				fitImage(false);
		}
	}
}

import starling.display.Sprite;

/** A sprite sized by its content: the width given by the body to its entries is ignored, the panel fits the image. */
class ContentSizedSprite extends Sprite
{
	override public function set width(value:Number):void
	{
		// nop
	}
}