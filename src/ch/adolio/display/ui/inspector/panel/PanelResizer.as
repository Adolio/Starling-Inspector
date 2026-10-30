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
	import flash.geom.Matrix;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.ui.Mouse;
	import org.osflash.signals.Signal;
	import starling.display.DisplayObject;
	import starling.display.Quad;
	import starling.display.Sprite;
	import starling.events.Event;
	import starling.events.Touch;
	import starling.events.TouchEvent;
	import starling.events.TouchPhase;
	import starling.utils.MatrixUtil;

	/**
	 * Resizer of a resizeable panel, grabbed to resize the panel from an edge or a corner (see <code>InspectorPanel</code>),
	 * the opposite sides staying in place.
	 *
	 * <p>Its grab area is invisible & centered on the panel outline, half outside the panel. Its feedback shows inside the
	 * panel while the resizer is hovered or dragged (see the <code>PANEL_RESIZER</code> settings of
	 * <code>InspectorConfiguration</code>).</p>
	 */
	public class PanelResizer extends Sprite
	{
		/** Top edge of the panel. */
		public static const TOP:String = "top";

		/** Bottom edge of the panel. */
		public static const BOTTOM:String = "bottom";

		/** Left edge of the panel. */
		public static const LEFT:String = "left";

		/** Right edge of the panel. */
		public static const RIGHT:String = "right";

		/** Top left corner of the panel. */
		public static const TOP_LEFT:String = "topLeft";

		/** Top right corner of the panel. */
		public static const TOP_RIGHT:String = "topRight";

		/** Bottom left corner of the panel. */
		public static const BOTTOM_LEFT:String = "bottomLeft";

		/** Bottom right corner of the panel. */
		public static const BOTTOM_RIGHT:String = "bottomRight";

		/** Dispatched with a resizer of any panel when its state changes. */
		public static const stateChanged:Signal = new Signal(PanelResizer);

		protected var _grabArea:Quad;
		private var _side:String;
		private var _feedback:DisplayObject;
		private var _isHovered:Boolean;
		private var _isDragged:Boolean;

		private static var _touchLocation:Point = new Point();
		private static var _boundsMatrix:Matrix = new Matrix();
		private static var _boundsPoint:Point = new Point();

		/**
		 * Creates the resizer of an edge or a corner of a panel.
		 *
		 * @param side The edge or the corner of the panel, one of the constants of this class
		 */
		public function PanelResizer(side:String)
		{
			_side = side;

			// the touches are caught by the transparent grab area
			_grabArea = new Quad(1, 1);
			_grabArea.alpha = 0;
			addChild(_grabArea);

			addEventListener(TouchEvent.TOUCH, onTouched);
			addEventListener(Event.REMOVED_FROM_STAGE, onRemovedFromStage);
		}

		/** Sets the feedback, shown above the grab area while the resizer is active. */
		protected function setFeedback(feedback:DisplayObject):void
		{
			_feedback = feedback;
			_feedback.touchable = false;
			_feedback.visible = isActive;
			addChild(_feedback);
		}

		/** The edge or the corner of the panel, one of the constants of this class. */
		public function get side():String
		{
			return _side;
		}

		/** Whether the resizer moves the left edge of the panel. */
		public function get resizesLeft():Boolean
		{
			return _side == LEFT || _side == TOP_LEFT || _side == BOTTOM_LEFT;
		}

		/** Whether the resizer moves the right edge of the panel. */
		public function get resizesRight():Boolean
		{
			return _side == RIGHT || _side == TOP_RIGHT || _side == BOTTOM_RIGHT;
		}

		/** Whether the resizer moves the top edge of the panel. */
		public function get resizesTop():Boolean
		{
			return _side == TOP || _side == TOP_LEFT || _side == TOP_RIGHT;
		}

		/** Whether the resizer moves the bottom edge of the panel. */
		public function get resizesBottom():Boolean
		{
			return _side == BOTTOM || _side == BOTTOM_LEFT || _side == BOTTOM_RIGHT;
		}

		/**
		 * Places the resizer on the outline of the panel.
		 *
		 * @param panelWidth The width of the panel
		 * @param panelHeight The height of the panel
		 */
		public function setPanelSize(panelWidth:Number, panelHeight:Number):void
		{
			// to override
		}

		/**
		 * The resizer has no size in the bounds of the panel, whose grab area stands out of the panel outline: an empty
		 * rectangle at its position.
		 */
		override public function getBounds(targetSpace:DisplayObject, out:Rectangle = null):Rectangle
		{
			if (out == null)
				out = new Rectangle();

			getTransformationMatrix(targetSpace, _boundsMatrix);
			MatrixUtil.transformCoords(_boundsMatrix, 0, 0, _boundsPoint);
			out.setTo(_boundsPoint.x, _boundsPoint.y, 0, 0);
			return out;
		}

		//---------------------------------------------------------------------
		//-- Event handlers
		//---------------------------------------------------------------------

		private function onTouched(e:TouchEvent):void
		{
			// a touch of another target means the resizer was left
			var touch:Touch = e.getTouch(this);
			if (!touch)
			{
				setState(false, false);
				return;
			}

			// dragged from the beginning to the end of a touch on the resizer, hovered while over it, which a lifted
			// finger is not
			var isDragged:Boolean = touch.phase == TouchPhase.BEGAN || touch.phase == TouchPhase.MOVED || touch.phase == TouchPhase.STATIONARY;
			var isOver:Boolean = hitTest(touch.getLocation(this, _touchLocation)) != null;
			setState(isOver && (touch.phase != TouchPhase.ENDED || Mouse.supportsCursor), isDragged);
		}

		private function onRemovedFromStage(e:Event):void
		{
			setState(false, false);
		}

		/** Leaves the active state, which a disposal through an ancestor still on stage does not do on its own. */
		override public function dispose():void
		{
			setState(false, false);

			super.dispose();
		}

		//---------------------------------------------------------------------
		//-- State
		//---------------------------------------------------------------------

		/** Whether the pointer is over the resizer. */
		public function get isHovered():Boolean
		{
			return _isHovered;
		}

		/** Whether a drag started on the resizer is in progress, the pointer being over the resizer or not. */
		public function get isDragged():Boolean
		{
			return _isDragged;
		}

		/** Whether the resizer is hovered or dragged, which shows its feedback. */
		public function get isActive():Boolean
		{
			return _isHovered || _isDragged;
		}

		private function setState(isHovered:Boolean, isDragged:Boolean):void
		{
			if (isHovered == _isHovered && isDragged == _isDragged)
				return;

			_isHovered = isHovered;
			_isDragged = isDragged;

			if (_feedback)
				_feedback.visible = isActive;

			stateChanged.dispatch(this);
		}
	}
}
