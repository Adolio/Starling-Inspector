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
	import ch.adolio.display.ui.inspector.entry.ColorInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.ColorSelectorPanel;
	import ch.adolio.display.ui.inspector.panel.InspectorPanel;
	import ch.adolio.display.ui.inspector.panel.PanelResizer;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import ch.adolio.utils.InspectionUtils;
	import feathers.core.FeathersControl;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import starling.core.Starling;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.display.Sprite;
	import starling.events.Touch;
	import starling.events.TouchPhase;

	/**
	 * Placement of panels within the screen, dragging & resizing, in a layer which is moved & scaled.
	 */
	public class InspectorPanelPlacementTest implements ITest
	{
		private static const EPSILON:Number = 1;

		private var _layer:Sprite;
		private var _screen:Rectangle;

		public function execute():void
		{
			_layer = new Sprite();
			_layer.x = 100;
			_layer.y = 50;
			_layer.scale = 0.5;
			InspectorConfiguration.ROOT_LAYER.addChild(_layer);
			_screen = Starling.current.stage.getScreenBounds(_layer);

			try
			{
				testTopLeftLimits();
				testBottomRightLimits();
				testOversizedPanel();
				testDragging();
				testResizing();
				testEdgeAndCornerResizing();
				testResizerState();
				testTouchesElsewhere();
				testFreePanel();
				testPanelPlacedByContainer();
			}
			finally
			{
				_layer.removeFromParent(true);
			}

			testColorSelectorPlacement();
		}

		private function testTopLeftLimits():void
		{
			var panel:TestPanel = new TestPanel();
			panel.x = _screen.left - 500;
			panel.y = _screen.top - 500;

			// checked once on stage
			_layer.addChild(panel);
			Assert.equalsNumber(panel.x, _screen.left, EPSILON, "Panel moved to the left edge");
			Assert.equalsNumber(panel.y, _screen.top, EPSILON, "Panel moved to the top edge");
			panel.removeFromParent(true);
		}

		private function testBottomRightLimits():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = 300;
			panel.height = 200;
			panel.x = _screen.right + 500;
			panel.y = _screen.bottom + 500;

			panel.checkScreenBounds();
			Assert.equalsNumber(panel.x, _screen.right - 300, EPSILON, "Panel moved to the right edge");
			Assert.equalsNumber(panel.y, _screen.bottom - 200, EPSILON, "Panel moved to the bottom edge");
			panel.removeFromParent(true);
		}

		private function testOversizedPanel():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = _screen.width * 2;
			panel.height = _screen.height * 2;

			panel.checkScreenBounds();
			Assert.equalsNumber(panel.width, _screen.width, EPSILON, "Panel width reduced to the screen width");
			Assert.equalsNumber(panel.height, _screen.height, EPSILON, "Panel height reduced to the screen height");
			Assert.equalsNumber(panel.x, _screen.left, EPSILON, "Oversized panel at the left edge");
			Assert.equalsNumber(panel.y, _screen.top, EPSILON, "Oversized panel at the top edge");
			panel.removeFromParent(true);
		}

		private function testDragging():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = 200;
			panel.height = 150;
			panel.x = _screen.left + 10;
			panel.y = _screen.top + 10;

			// a move on screen is scaled into the layer
			var grab:Point = panel.localToGlobal(new Point(5, 5));
			panel.dragHeader(grab.x, grab.y, grab.x + 40, grab.y + 20);
			Assert.equalsNumber(panel.x, _screen.left + 10 + 80, EPSILON, "Panel x after dragging");
			Assert.equalsNumber(panel.y, _screen.top + 10 + 40, EPSILON, "Panel y after dragging");
			panel.removeFromParent(true);
		}

		private function testResizing():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = 200;
			panel.height = 150;
			panel.x = _screen.left + 10;
			panel.y = _screen.top + 10;

			// a move on screen is scaled into the layer
			var grab:Point = panel.localToGlobal(new Point(198, 148));
			panel.dragResizer(PanelResizer.BOTTOM_RIGHT, grab.x, grab.y, grab.x + 40, grab.y + 20);
			Assert.equalsNumber(panel.width, 200 + 80, EPSILON, "Panel width after resizing");
			Assert.equalsNumber(panel.height, 150 + 40, EPSILON, "Panel height after resizing");

			// limited by the screen
			grab = panel.localToGlobal(new Point(panel.width - 2, panel.height - 2));
			panel.dragResizer(PanelResizer.BOTTOM_RIGHT, grab.x, grab.y, grab.x + 5000, grab.y + 5000);
			Assert.equalsNumber(panel.width, _screen.right - panel.x, EPSILON, "Panel width limited by the screen");
			Assert.equalsNumber(panel.height, _screen.bottom - panel.y, EPSILON, "Panel height limited by the screen");
			panel.removeFromParent(true);
		}

		private function testEdgeAndCornerResizing():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = 200;
			panel.height = 150;
			panel.x = _screen.left + 100;
			panel.y = _screen.top + 100;

			try
			{
				// the edges & corners are grabbed across the outline, from outside the panel too, without changing its bounds
				var outside:Number = InspectorConfiguration.PANEL_EDGE_RESIZER_GRAB_SIZE * 0.25;
				assertResizerHit(panel, PanelResizer.TOP, new Point(panel.width * 0.5, -outside));
				assertResizerHit(panel, PanelResizer.BOTTOM, new Point(panel.width * 0.5, panel.height + outside));
				assertResizerHit(panel, PanelResizer.LEFT, new Point(-outside, panel.height * 0.5));
				assertResizerHit(panel, PanelResizer.RIGHT, new Point(panel.width + outside, panel.height * 0.5));
				assertResizerHit(panel, PanelResizer.TOP_LEFT, new Point(-outside, -outside));
				assertResizerHit(panel, PanelResizer.BOTTOM_RIGHT, new Point(panel.width + outside, panel.height + outside));
				var bounds:Rectangle = panel.getBounds(panel);
				Assert.isTrue(bounds.x == 0 && bounds.y == 0 && bounds.width == panel.width && bounds.height == panel.height, "Panel bounds without the grab areas: " + bounds);

				// each edge extends its side only, a move on screen being scaled into the layer
				moveResizer(panel, PanelResizer.RIGHT, 40, 0);
				assertFrame(panel, _screen.left + 100, _screen.top + 100, 280, 150, "right edge");
				moveResizer(panel, PanelResizer.BOTTOM, 0, 20);
				assertFrame(panel, _screen.left + 100, _screen.top + 100, 280, 190, "bottom edge");
				moveResizer(panel, PanelResizer.LEFT, -20, 0);
				assertFrame(panel, _screen.left + 60, _screen.top + 100, 320, 190, "left edge");
				moveResizer(panel, PanelResizer.TOP, 0, -10);
				assertFrame(panel, _screen.left + 60, _screen.top + 80, 320, 210, "top edge");

				// a corner extends both its edges
				moveResizer(panel, PanelResizer.TOP_LEFT, -10, -10);
				assertFrame(panel, _screen.left + 40, _screen.top + 60, 340, 230, "top left corner");

				// shrinking from the left & top stops at the minimum size, the opposite side staying in place
				var right:Number = panel.x + panel.width;
				var bottom:Number = panel.y + panel.height;
				moveResizer(panel, PanelResizer.LEFT, 5000, 0);
				moveResizer(panel, PanelResizer.TOP, 0, 5000);
				assertFrame(panel, right - InspectorConfiguration.PANEL_MIN_WIDTH, bottom - InspectorConfiguration.PANEL_MIN_HEIGHT,
					InspectorConfiguration.PANEL_MIN_WIDTH, InspectorConfiguration.PANEL_MIN_HEIGHT, "smallest size");

				// extending to the left & top stops at the screen, the opposite side staying in place
				moveResizer(panel, PanelResizer.LEFT, -5000, 0);
				moveResizer(panel, PanelResizer.TOP, 0, -5000);
				assertFrame(panel, _screen.left, _screen.top, right - _screen.left, bottom - _screen.top, "screen limits");
			}
			finally
			{
				panel.removeFromParent(true);
			}

			// no resizers on a panel which cannot be resized
			var fixedPanel:TestPanel = new TestPanel(false);
			Assert.isNull(fixedPanel.findResizer(PanelResizer.LEFT), "No resizer without resizing");
			fixedPanel.dispose();
		}

		private function testResizerState():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = 200;
			panel.height = 150;
			panel.x = _screen.left + 100;
			panel.y = _screen.top + 100;

			var changes:Vector.<String> = new Vector.<String>();
			var onStateChanged:Function = function(resizer:PanelResizer):void
			{
				changes.push(resizer.side + ":" + (resizer.isHovered ? "hovered" : "-") + "," + (resizer.isDragged ? "dragged" : "-") + "," + (resizer.isActive ? "active" : "-"));
			};
			PanelResizer.stateChanged.add(onStateChanged);

			try
			{
				// the state of a resizer, notified when it changes, for applications showing their own cursor
				var resizer:PanelResizer = panel.findResizer(PanelResizer.LEFT);
				// away along the edge, past the panel end, since the dragged edge follows the pointer across
				var on:Point = resizer.localToGlobal(new Point(0, 10));
				var away:Point = resizer.localToGlobal(new Point(0, 1000));
				TouchSimulator.touch(resizer, TouchPhase.HOVER, on.x, on.y);
				TouchSimulator.touch(resizer, TouchPhase.HOVER, on.x, on.y + 1);
				TouchSimulator.touch(resizer, TouchPhase.BEGAN, on.x, on.y);
				TouchSimulator.touch(resizer, TouchPhase.MOVED, away.x, away.y);
				TouchSimulator.touch(resizer, TouchPhase.ENDED, away.x, away.y);
				Assert.isTrue(changes.join(" ") == "left:hovered,-,active left:hovered,dragged,active left:-,dragged,active left:-,-,-",
					"Resizer states notified on changes: " + changes.join(" "));

				// a resizer disposed through an ancestor, without leaving the stage, is notified as inactive
				var container:Sprite = new Sprite();
				_layer.addChild(container);
				var otherPanel:TestPanel = new TestPanel();
				container.addChild(otherPanel);
				var otherResizer:PanelResizer = otherPanel.findResizer(PanelResizer.TOP);
				var over:Point = otherResizer.localToGlobal(new Point(10, 0));
				TouchSimulator.touch(otherResizer, TouchPhase.HOVER, over.x, over.y);
				container.dispose();
				container.removeFromParent();
				Assert.isTrue(changes[changes.length - 1] == "top:-,-,-", "Resizer disposed while active notified as inactive: " + changes.join(" "));
			}
			finally
			{
				PanelResizer.stateChanged.remove(onStateChanged);
				panel.removeFromParent(true);
			}
		}

		/** Asserts that a point of the panel space touches a resizer. */
		private static function assertResizerHit(panel:TestPanel, side:String, point:Point):void
		{
			var resizer:PanelResizer = panel.findResizer(side);
			var target:DisplayObject = panel.hitTest(point);
			Assert.isTrue(target == resizer || InspectionUtils.isChildOf(resizer, target), "Resizer touched outside the panel: " + side + " at " + point);
		}

		/** Drags a resizer of a panel by a move on screen. */
		private static function moveResizer(panel:TestPanel, side:String, moveX:Number, moveY:Number):void
		{
			var resizer:DisplayObject = panel.findResizer(side);
			var from:Point = resizer.localToGlobal(new Point(1, 1));
			TouchSimulator.drag(resizer, from.x, from.y, from.x + moveX, from.y + moveY);
		}

		private static function assertFrame(panel:InspectorPanel, x:Number, y:Number, width:Number, height:Number, context:String):void
		{
			Assert.isTrue(Math.abs(panel.x - x) <= EPSILON && Math.abs(panel.y - y) <= EPSILON
				&& Math.abs(panel.width - width) <= EPSILON && Math.abs(panel.height - height) <= EPSILON,
				"Panel frame after the " + context + ": " + [panel.x, panel.y, panel.width, panel.height] + ", expected: " + [x, y, width, height]);
		}

		private function testTouchesElsewhere():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = 200;
			panel.height = 150;
			panel.x = _screen.left + 10;
			panel.y = _screen.top + 10;

			// another finger moving elsewhere, first in the events
			var elsewhere:Sprite = new Sprite();
			var otherTouches:Vector.<Touch> = Vector.<Touch>([TouchSimulator.createTouch(1, elsewhere, TouchPhase.MOVED, 900, 700)]);

			// the touch on the header drives the dragging
			var grab:Point = panel.localToGlobal(new Point(5, 5));
			panel.dragHeader(grab.x, grab.y, grab.x + 40, grab.y + 20, otherTouches);
			Assert.equalsNumber(panel.x, _screen.left + 10 + 80, EPSILON, "Panel x after dragging along another touch");
			Assert.equalsNumber(panel.y, _screen.top + 10 + 40, EPSILON, "Panel y after dragging along another touch");

			// the touch on the bottom right corner drives the resizing
			grab = panel.localToGlobal(new Point(198, 148));
			panel.dragResizer(PanelResizer.BOTTOM_RIGHT, grab.x, grab.y, grab.x + 40, grab.y + 20, otherTouches);
			Assert.equalsNumber(panel.width, 200 + 80, EPSILON, "Panel width after resizing along another touch");
			Assert.equalsNumber(panel.height, 150 + 40, EPSILON, "Panel height after resizing along another touch");
			panel.removeFromParent(true);
		}

		private function testFreePanel():void
		{
			var panel:TestPanel = new TestPanel();
			panel.staysInScreenBounds = false;
			panel.x = _screen.left - 500;
			_layer.addChild(panel);
			Assert.equalsNumber(panel.x, _screen.left - 500, EPSILON, "Free panel not moved once on stage");

			panel.setupHeightFromContent();
			Assert.equalsNumber(panel.x, _screen.left - 500, EPSILON, "Free panel not moved by its height setup");
			panel.removeFromParent(true);
		}

		private function testPanelPlacedByContainer():void
		{
			var panel:TestPanel = new TestPanel();
			Assert.isTrue(panel.staysInScreenBounds, "Panel staying in the screen bounds by default");

			// a container placed for a narrower panel, positioned for the new one only once it is added
			var container:Sprite = new Sprite();
			container.x = _screen.right - 210;
			_layer.addChild(container);
			try
			{
				panel.width = 300;
				panel.height = 150;
				panel.staysInScreenBounds = false;
				container.addChild(panel);
				container.x = _screen.right - 310;
				Assert.equalsNumber(panel.x, 0, EPSILON, "Panel left where its container places it");
				Assert.isFalse(panel.staysInScreenBounds, "Panel free from the screen bounds");
			}
			finally
			{
				container.removeFromParent(true);
			}
		}

		private function testColorSelectorPlacement():void
		{
			var rootLayer:DisplayObjectContainer = InspectorConfiguration.ROOT_LAYER;
			var panel:InspectorPanel = new InspectorPanel();
			var entry:ColorInspectorEntry = new ColorInspectorEntry("Color", function():uint { return 0x123456; }, function(value:uint):void {});
			panel.addEntry(entry);
			rootLayer.y = 50;
			rootLayer.addChild(panel);

			try
			{
				// the color selector opens aside the panel, at the height of the touch
				var preview:DisplayObject = findPreview(entry);
				var touchPosition:Point = preview.localToGlobal(new Point(2, 2));
				TouchSimulator.touch(preview, TouchPhase.ENDED, touchPosition.x, touchPosition.y);

				var selector:ColorSelectorPanel = findChildOfType(rootLayer, ColorSelectorPanel) as ColorSelectorPanel;
				Assert.isNotNull(selector, "Color selector opened");
				Assert.equalsNumber(selector.x, panel.x + panel.width + InspectorConfiguration.COMPONENTS_PADDING, EPSILON, "Color selector aside the panel");
				Assert.equalsNumber(selector.y, rootLayer.globalToLocal(touchPosition).y, EPSILON, "Color selector at the height of the touch");
				selector.close();
			}
			finally
			{
				panel.removeFromParent(true);
				rootLayer.y = 0;
			}
		}

		private static function findPreview(entry:ColorInspectorEntry):DisplayObject
		{
			// the color preview is the only child which is not a Feathers component
			for (var i:int = 0; i < entry.numChildren; i++)
			{
				if (entry.getChildAt(i) is Sprite && !(entry.getChildAt(i) is FeathersControl))
					return entry.getChildAt(i);
			}

			throw new Error("No color preview.");
		}

		private static function findChildOfType(container:DisplayObjectContainer, type:Class):DisplayObject
		{
			for (var i:int = 0; i < container.numChildren; i++)
			{
				if (container.getChildAt(i) is type)
					return container.getChildAt(i);
			}

			return null;
		}
	}
}

import ch.adolio.display.ui.inspector.panel.InspectorPanel;
import ch.adolio.display.ui.inspector.panel.PanelResizer;
import ch.adolio.display.ui.inspector.test.TouchSimulator;
import starling.events.Touch;

/** Panel simulating the touches of the user on its header & resizers, and exposing its resizers. */
class TestPanel extends InspectorPanel
{
	public function TestPanel(isResizeable:Boolean = true)
	{
		super(true, isResizeable);
	}

	public function findResizer(side:String):PanelResizer
	{
		for each (var resizer:PanelResizer in _resizers)
		{
			if (resizer.side == side)
				return resizer;
		}

		return null;
	}

	public function dragHeader(fromX:Number, fromY:Number, toX:Number, toY:Number, otherTouches:Vector.<Touch> = null):void
	{
		TouchSimulator.drag(_headerBackground, fromX, fromY, toX, toY, otherTouches);
	}

	public function dragResizer(side:String, fromX:Number, fromY:Number, toX:Number, toY:Number, otherTouches:Vector.<Touch> = null):void
	{
		TouchSimulator.drag(findResizer(side), fromX, fromY, toX, toY, otherTouches);
	}
}
