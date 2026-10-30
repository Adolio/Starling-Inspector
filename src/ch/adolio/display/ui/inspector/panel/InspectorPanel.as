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
	import ch.adolio.display.ui.inspector.entry.InspectorEntry;
	import ch.adolio.display.ui.inspector.entry.SeparatorInspectorEntry;
	import feathers.controls.Button;
	import feathers.controls.Label;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import starling.core.Starling;
	import starling.display.DisplayObject;
	import starling.display.Quad;
	import starling.display.Sprite;
	import starling.events.Event;
	import starling.events.Touch;
	import starling.events.TouchEvent;
	import starling.events.TouchPhase;

	/**
	 * Base of the inspector panels: a header with the title & the close & refresh buttons, a body showing the entries, &
	 * a footer. The header & the footer drag the panel, which keeps itself within the screen by default. A resizeable
	 * panel is resized from its edges & corners (see <code>PanelResizer</code>), the opposite sides staying in place.
	 *
	 * <p>Subclasses create their entries in <code>createEntries</code>.</p>
	 */
	public class InspectorPanel extends Sprite
	{
		// panel
		protected var _preferredWidth:Number = InspectorConfiguration.PANEL_DEFAULT_WIDTH;
		protected var _preferredHeight:Number = InspectorConfiguration.PANEL_DEFAULT_HEIGHT;
		protected var _isHeightFromContent:Boolean = isNaN(InspectorConfiguration.PANEL_DEFAULT_HEIGHT) || InspectorConfiguration.PANEL_DEFAULT_HEIGHT <= 0;

		// dragging
		protected var _isDraggable:Boolean = true;
		protected var _dragOffset:Point = new Point();
		protected var _positionAtGrab:Point = new Point();
		protected var _staysInScreenBounds:Boolean = true;

		// header
		protected var _header:Sprite;
		protected var _headerBackground:Quad;
		protected var _titleLabel:Label;
		protected var _closeButton:Button;
		protected var _refreshButton:Button;

		// body
		protected var _bodyContainer:Sprite;
		protected var _body:InspectorBody;
		private var _defaultBody:InspectorBody;

		// footer
		protected var _footer:Sprite;
		protected var _footerBackground:Quad;

		// edge & corner resizers, of the resizeable panels
		private var _isResizeable:Boolean;
		protected var _resizers:Vector.<PanelResizer>;
		private var _resizeGrabLocation:Point = new Point();
		private var _widthAtGrab:Number;
		private var _heightAtGrab:Number;

		// screen
		private static var _screenBounds:Rectangle = new Rectangle();
		private static var _touchLocation:Point = new Point();

		// state
		protected var _isDisposed:Boolean;
		protected var _disposesOnClose:Boolean = false;

		/**
		 * Creates a panel of the default size (see <code>InspectorConfiguration</code>), whose height follows its entries
		 * when no default height is configured, until a height is set.
		 *
		 * @param isClosable Whether the header shows a close button
		 * @param isResizeable Whether the edges & corners resize the panel
		 * @param isRefreshable Whether the header shows a button refreshing the entries
		 */
		public function InspectorPanel(isClosable:Boolean = true, isResizeable:Boolean = true, isRefreshable:Boolean = true)
		{
			_isResizeable = isResizeable;

			// header
			_header = new Sprite();
			addChild(_header);

			_titleLabel = new Label();
			_titleLabel.styleName = InspectorConfiguration.STYLE_NAME_LABEL_PANEL_TITLE;
			_titleLabel.text = "Title";
			_titleLabel.minHeight = InspectorConfiguration.PANEL_HEADER_MIN_HEIGHT;
			_titleLabel.touchable = false;
			_titleLabel.validate();

			_headerBackground = new Quad(_preferredWidth, _titleLabel.height, InspectorConfiguration.COLOR_PANEL_HEADER_BACKGROUND_COLOR);
			_headerBackground.alpha = InspectorConfiguration.COLOR_PANEL_HEADER_BACKGROUND_ALPHA;
			_header.addChild(_headerBackground);

			_header.addChild(_titleLabel);

			_refreshButton = new Button();
			_refreshButton.styleName = InspectorConfiguration.STYLE_NAME_PANEL_REFRESH_BUTTON;
			_refreshButton.height = _header.height;
			_refreshButton.label = "Refresh";
			_refreshButton.maxHeight = _header.height;
			_refreshButton.visible = isRefreshable;
			_refreshButton.validate();
			_header.addChild(_refreshButton);

			_closeButton = new Button();
			_closeButton.styleName = InspectorConfiguration.STYLE_NAME_PANEL_CLOSE_BUTTON;
			_closeButton.height = _headerBackground.height;
			_closeButton.label = "X";
			_closeButton.maxWidth = InspectorConfiguration.PANEL_CLOSE_BUTTON_MAX_WIDTH;
			_closeButton.visible = isClosable;
			_closeButton.validate();
			_header.addChild(_closeButton);

			// body
			_bodyContainer = new Sprite();
			_bodyContainer.y = _header.y + _header.height;
			addChild(_bodyContainer);

			// default body
			_body = _defaultBody = new DefaultInspectorBody(this);
			_bodyContainer.addChild(_body);

			// footer
			_footer = new Sprite();
			addChild(_footer);
			_footerBackground = new Quad(_preferredWidth, InspectorConfiguration.PANEL_FOOTER_HEIGHT, InspectorConfiguration.COLOR_PANEL_FOOTER_BACKGROUND_COLOR);
			_footerBackground.alpha = InspectorConfiguration.COLOR_PANEL_FOOTER_BACKGROUND_ALPHA;
			_footer.addChild(_footerBackground);

			// edge & corner resizers
			if (_isResizeable)
				createResizers();

			// create entries
			createEntries();

			// setup size
			setupWidth();
			setupHeight();

			// register to stage events
			addEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
			addEventListener(Event.REMOVED_FROM_STAGE, onRemovedFromStage);
		}

		/**
		 * Setups the panel width to the default/preferred value.
		 */
		public function setupWidth():void
		{
			width = _preferredWidth;
		}

		/**
		 * Setups the panel height to the preferred value, or from the content while the panel has no set height
		 * (no default height configured & no height set since).
		 */
		public function setupHeight():void
		{
			if (_isHeightFromContent)
				setupHeightFromContent();
			else
				height = _preferredHeight;
		}

		/**
		 * Creates the inspector entries.
		 *
		 * This method is called during the construction of the panel.
		 * It should be overridden to create the inspector entries.
		 */
		protected function createEntries():void
		{
			// to override
		}

		override public function dispose():void
		{
			// unregister from stage events
			removeEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
			removeEventListener(Event.REMOVED_FROM_STAGE, onRemovedFromStage);

			// dispose parent
			super.dispose();
			_isDisposed = true;

			// nullify references
			_dragOffset = null;
			_positionAtGrab = null;
			_header = null;
			_headerBackground = null;
			_titleLabel = null;
			_closeButton = null;
			_refreshButton = null;
			_bodyContainer = null;
			_body = null;
			_defaultBody = null;
			_footer = null;
			_footerBackground = null;
			_resizeGrabLocation = null;
			_resizers = null;
		}

		/** Whether the panel was disposed. */
		public function get isDisposed():Boolean
		{
			return _isDisposed;
		}

		/**
		 * Whether the close button of the header disposes the panel (false by default), for a panel made for one use.
		 *
		 * <p>Only the close button follows it: <code>close</code> disposes the panel only when asked.</p>
		 */
		public function get disposesOnClose():Boolean
		{
			return _disposesOnClose;
		}

		public function set disposesOnClose(value:Boolean):void
		{
			_disposesOnClose = value;
		}

		private function createResizers():void
		{
			// the corners above the edges
			_resizers = new <PanelResizer>[
				new PanelEdgeResizer(PanelResizer.TOP),
				new PanelEdgeResizer(PanelResizer.BOTTOM),
				new PanelEdgeResizer(PanelResizer.LEFT),
				new PanelEdgeResizer(PanelResizer.RIGHT),
				new PanelCornerResizer(PanelResizer.TOP_LEFT),
				new PanelCornerResizer(PanelResizer.TOP_RIGHT),
				new PanelCornerResizer(PanelResizer.BOTTOM_LEFT),
				new PanelCornerResizer(PanelResizer.BOTTOM_RIGHT)
			];

			for each (var resizer:PanelResizer in _resizers)
				addChild(resizer);
		}

		/** Places the edge & corner resizers on the panel outline. */
		private function placeResizers():void
		{
			// the height is unknown during the first width setup
			if (!_resizers || isNaN(_preferredHeight))
				return;

			for each (var resizer:PanelResizer in _resizers)
				resizer.setPanelSize(_preferredWidth, _preferredHeight);
		}

		/** The title shown in the header. */
		public function get title():String
		{
			return _titleLabel.text;
		}

		public function set title(value:String):void
		{
			_titleLabel.text = value;
		}

		/**
		 * Removes the panel from its parent.
		 *
		 * @param dispose Whether to dispose the panel as well, when it is not meant to be shown again
		 */
		public function close(dispose:Boolean = false):void
		{
			removeFromParent(dispose);
		}

		/**
		 * Moves the panel within the screen, and reduces its size to the size of the screen when it is larger.
		 *
		 * <p>The screen bounds are taken in the space of the parent, where the panel is placed.</p>
		 */
		public function checkScreenBounds():void
		{
			// compute screen bounds in the parent space
			Starling.current.stage.getScreenBounds(parent, _screenBounds);
			var panelBounds:Rectangle = bounds;

			// check top
			if (panelBounds.top < _screenBounds.top)
				y = _screenBounds.top;

			// check bottom
			if (panelBounds.bottom > _screenBounds.bottom)
			{
				// resize if larger than the screen
				if (panelBounds.height > _screenBounds.height)
				{
					height = _screenBounds.height;
					panelBounds = bounds; // update bounds
				}

				// move up
				y = _screenBounds.bottom - panelBounds.height;
			}

			// check left
			if (panelBounds.left < _screenBounds.left)
				x = _screenBounds.left;

			// check right
			if (panelBounds.right > _screenBounds.right)
			{
				// resize if larger than the screen
				if (panelBounds.width > _screenBounds.width)
				{
					width = _screenBounds.width;
					panelBounds = bounds; // update bounds
				}

				// move left
				x = _screenBounds.right - panelBounds.width;
			}
		}

		/** Moves the panel above the other children of its parent. */
		public function bringInFront():void
		{
			// check that panel is in front
			if (parent.getChildIndex(this) != parent.numChildren-1)
				parent.addChild(this);
		}

		//---------------------------------------------------------------------
		//-- Event handlers
		//---------------------------------------------------------------------

		protected function onAddedToStage(e:Event):void
		{
			// measure the content added since the last setup, or only check screen bounds
			if (_isHeightFromContent)
				setupHeightFromContent();
			else if (_staysInScreenBounds)
				checkScreenBounds();

			// keep the resizers above the children added by subclasses
			for each (var resizer:PanelResizer in _resizers)
				addChild(resizer);

			// invalidate components
			_titleLabel.invalidate();
			_closeButton.invalidate();
			_refreshButton.invalidate();

			// register to events
			registerToEvents();
		}

		protected function onRemovedFromStage(e:Event):void
		{
			unregisterFromEvents()
		}

		protected function registerToEvents():void
		{
			_headerBackground.addEventListener(TouchEvent.TOUCH, onHeaderTouched);
			_footerBackground.addEventListener(TouchEvent.TOUCH, onHeaderTouched);
			_closeButton.addEventListener(Event.TRIGGERED, onCloseButtonTriggered);
			_refreshButton.addEventListener(Event.TRIGGERED, onRefreshButtonTriggered);

			for each (var resizer:PanelResizer in _resizers)
				resizer.addEventListener(TouchEvent.TOUCH, onResizerTouched);
		}

		protected function unregisterFromEvents():void
		{
			_headerBackground.removeEventListener(TouchEvent.TOUCH, onHeaderTouched);
			_footerBackground.removeEventListener(TouchEvent.TOUCH, onHeaderTouched);
			_closeButton.removeEventListener(Event.TRIGGERED, onCloseButtonTriggered);
			_refreshButton.removeEventListener(Event.TRIGGERED, onRefreshButtonTriggered);

			for each (var resizer:PanelResizer in _resizers)
				resizer.removeEventListener(TouchEvent.TOUCH, onResizerTouched);
		}

		private function onHeaderTouched(e:TouchEvent):void
		{
			if (!_isDraggable)
				return;

			// the touch on the header or the footer, other touches being elsewhere
			var touch:Touch = e.getTouch(e.currentTarget as DisplayObject);
			if (!touch)
				return;

			switch (touch.phase)
			{
				case TouchPhase.BEGAN:

					// setup drag, in the parent space where the panel moves
					touch.getLocation(parent, _dragOffset);
					_positionAtGrab.x = x;
					_positionAtGrab.y = y;

					// bring panel in front
					bringInFront();

					break;
				case TouchPhase.MOVED:

					// update position
					touch.getLocation(parent, _touchLocation);
					x = _positionAtGrab.x + Math.round(_touchLocation.x - _dragOffset.x);
					y = _positionAtGrab.y + Math.round(_touchLocation.y - _dragOffset.y);

					// check bounds
					if (_staysInScreenBounds)
						checkScreenBounds();

					break;
			}
		}

		private function onResizerTouched(e:TouchEvent):void
		{
			var resizer:PanelResizer = e.currentTarget as PanelResizer;
			var touch:Touch = e.getTouch(resizer);
			if (!touch)
				return;

			switch (touch.phase)
			{
				case TouchPhase.BEGAN:

					// setup the grab, in the parent space where the panel is placed & sized
					touch.getLocation(parent, _resizeGrabLocation);
					_positionAtGrab.x = x;
					_positionAtGrab.y = y;
					_widthAtGrab = width;
					_heightAtGrab = height;

					// bring panel in front
					bringInFront();

					break;
				case TouchPhase.MOVED:

					// update the grabbed edges
					touch.getLocation(parent, _touchLocation);
					Starling.current.stage.getScreenBounds(parent, _screenBounds);
					resizeFrom(resizer, Math.round(_touchLocation.x - _resizeGrabLocation.x), Math.round(_touchLocation.y - _resizeGrabLocation.y));
					break;
			}
		}

		/** Resizes the panel from the edges of a resizer by a move since the grab, the opposite edges staying in place. */
		private function resizeFrom(resizer:PanelResizer, moveX:Number, moveY:Number):void
		{
			var right:Number = _positionAtGrab.x + _widthAtGrab;
			var bottom:Number = _positionAtGrab.y + _heightAtGrab;

			// the size setters keep the minimum size: the left & top edges follow the size set
			if (resizer.resizesLeft)
			{
				width = Math.min(_widthAtGrab - moveX, right - _screenBounds.left);
				x = right - width;
			}
			else if (resizer.resizesRight)
			{
				width = Math.min(_widthAtGrab + moveX, _screenBounds.right - x);
			}

			if (resizer.resizesTop)
			{
				height = Math.min(_heightAtGrab - moveY, bottom - _screenBounds.top);
				y = bottom - height;
			}
			else if (resizer.resizesBottom)
			{
				height = Math.min(_heightAtGrab + moveY, _screenBounds.bottom - y);
			}
		}

		private function onCloseButtonTriggered(event:Event):void
		{
			close(_disposesOnClose);
		}

		protected function onRefreshButtonTriggered(event:Event):void
		{
			updateEntries();
		}

		//---------------------------------------------------------------------
		//-- Entries management
		//---------------------------------------------------------------------

		/** Adds a separator entry showing a title to the body. */
		protected function addSeparatorEntry(title:String):SeparatorInspectorEntry
		{
			return _body.addSeparatorEntry(title);
		}

		/** Adds an entry to the body (see <code>InspectorBody.addEntry</code>). */
		public function addEntry(entry:DisplayObject):void
		{
			_body.addEntry(entry);
		}

		/** Removes the entries of the body, disposing them as well when asked. */
		public function removeEntries(dispose:Boolean = false):void
		{
			_body.removeEntries(dispose);
		}

		/** Refreshes all entries from values. */
		public function updateEntries():void
		{
			// handle unset body
			if (!_body)
				return;

			// update entries
			for each (var entry:DisplayObject in _body.entries)
			{
				if (entry is InspectorEntry)
					(entry as InspectorEntry).refresh();
			}
		}

		/** The body showing the entries, <code>null</code> when none is set. */
		public function get body():InspectorBody
		{
			return _body;
		}

		/**
		 * Replaces the body shown by the panel.
		 *
		 * <p>A body which is set stays owned by its creator: the panel does not dispose it when it is replaced. The
		 * default body created by the panel is disposed once replaced.</p>
		 */
		public function set body(body:InspectorBody):void
		{
			if (_defaultBody && _defaultBody != body)
			{
				_defaultBody.removeFromParent(true);
				_defaultBody = null;
			}

			_body = body;

			_bodyContainer.removeChildren();

			if (_body)
			{
				_bodyContainer.addChild(_body);
				_body.width = computeBodyWidth();
				_body.height = computeBodyHeight();
			}
		}

		/** Returns the width given to the body: the width of the panel. */
		public function computeBodyWidth():Number
		{
			return width;
		}

		/** Returns the height given to the body: the height of the panel without the header & the footer. */
		public function computeBodyHeight():Number
		{
			return height - (_header.height + _footer.height);
		}

		//---------------------------------------------------------------------
		//-- Drag management
		//---------------------------------------------------------------------

		/** Whether the header & the footer drag the panel (true by default). */
		public function get isDraggable():Boolean
		{
			return _isDraggable;
		}

		public function set isDraggable(value:Boolean):void
		{
			_isDraggable = value;
		}

		/**
		 * Whether the panel keeps itself within the screen (true by default): when added to the stage, dragged, or
		 * when its height follows its content.
		 *
		 * <p>Disable it for a panel placed by its parent, especially a parent positioned only once the panel is added:
		 * the panel would otherwise move itself to fit the previous position of its parent.</p>
		 */
		public function get staysInScreenBounds():Boolean
		{
			return _staysInScreenBounds;
		}

		public function set staysInScreenBounds(value:Boolean):void
		{
			_staysInScreenBounds = value;
		}

		//---------------------------------------------------------------------
		//-- Size management
		//---------------------------------------------------------------------

		/**
		 * Setups the panel height from its content.
		 *
		 * <p>The height then follows the content, measured again each time the panel is added to the stage, until a
		 * height is set.</p>
		 */
		public function setupHeightFromContent():void
		{
			height = computeContentHeight();

			// follow the content until a height is set
			_isHeightFromContent = true;

			if (_staysInScreenBounds)
				checkScreenBounds();
		}

		/** Returns the height needed to show the whole content of the panel. */
		protected function computeContentHeight():Number
		{
			if (!_body)
				return _header.height + _footer.height;

			_body.setupHeightFromContent();
			return _header.height + _body.height + _footer.height;
		}

		override public function get width():Number
		{
			return _preferredWidth;
		}

		override public function set width(value:Number):void
		{
			// check minimal allowed width
			if (value < InspectorConfiguration.PANEL_MIN_WIDTH)
				value = InspectorConfiguration.PANEL_MIN_WIDTH;

			// update components
			_preferredWidth = value;
			var usedSpace:Number = 0;

			if (_closeButton.visible)
			{
				_closeButton.x = _preferredWidth - usedSpace - _closeButton.width;
				usedSpace += _closeButton.width;
			}

			if (_refreshButton.visible)
			{
				_refreshButton.x = _preferredWidth - usedSpace - _refreshButton.width;
				usedSpace += _refreshButton.width;
			}

			_titleLabel.width = _preferredWidth - usedSpace;
			_headerBackground.width = _preferredWidth;
			_footerBackground.width = _preferredWidth;

			placeResizers();

			// update body
			if (_body)
				_body.width = computeBodyWidth();
		}

		override public function get height():Number
		{
			return _preferredHeight;
		}

		override public function set height(value:Number):void
		{
			// check minimal allowed height
			if (value < InspectorConfiguration.PANEL_MIN_HEIGHT)
				value = InspectorConfiguration.PANEL_MIN_HEIGHT;

			// update components
			_preferredHeight = value;
			_isHeightFromContent = false;
			_footer.y = _preferredHeight - _footer.height;
			placeResizers();

			// update body
			if (_body)
				_body.height = computeBodyHeight();
		}
	}
}