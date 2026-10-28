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
	import ch.adolio.display.shape.BorderedRectangle;
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.display.ui.inspector.entry.ActionInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.BlendModeInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.CheckInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.ColorInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.InspectorEntry;
	import ch.adolio.display.ui.inspector.entry.LabelInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.ObjectReferenceInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.SliderInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextInputInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextureInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.ObjectInspectorPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import feathers.events.FeathersEventType;
	import starling.core.Starling;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.display.Quad;
	import starling.display.Sprite;
	import starling.events.Event;
	import starling.textures.Texture;

	public class ObjectInspectorPanelTest implements ITest
	{
		private static const EPSILON:Number = 1e-9;

		private var _panel:ObjectInspectorPanel;
		private var _object:InspectedObject;

		public function execute():void
		{
			_panel = ObjectInspectorPanel.instance;
			_object = new InspectedObject();
			_object.texture = Texture.fromColor(2, 2, 0xff0000);

			try
			{
				_panel.object = _object;

				testInspection();
				testEntriesTypes();
				testGuessedLimits();
				testEditing();
				testMethods();
				testReferences();
				testRefresh();
				testClosing();
				testNoObject();
				testDisplayObjectOverlay();
				testOtherPanel();
				testFailingMembers();
				testStageMembers();
				testDisposal();
			}
			finally
			{
				if (!_panel.isDisposed)
					_panel.close();

				_object.texture.dispose();
			}
		}

		private function testInspection():void
		{
			Assert.isTrue(_panel.object == _object, "Inspected object");
			Assert.isTrue(_panel.parent == InspectorConfiguration.ROOT_LAYER, "Panel added to the root layer");
			Assert.isTrue(_panel.title == "[InspectedObject]", "Title: " + _panel.title);
		}

		private function testEntriesTypes():void
		{
			assertEntryType("flag", CheckInspectorEntry);
			assertEntryType("ratio", SliderInspectorEntry);
			assertEntryType("count", SliderInspectorEntry);
			assertEntryType("amount", SliderInspectorEntry);
			assertEntryType("label", TextInputInspectorEntry);
			assertEntryType("tintColor", ColorInspectorEntry);
			assertEntryType("blendMode", BlendModeInspectorEntry);
			assertEntryType("alpha", SliderInspectorEntry);
			assertEntryType("rotation", SliderInspectorEntry);
			assertEntryType("tuned", SliderInspectorEntry);
			assertEntryType("child", ObjectReferenceInspectorEntry);
			assertEntryType("missing", ObjectReferenceInspectorEntry);
			assertEntryType("texture", TextureInspectorEntry);
			assertEntryType("readOnlyTexture", TextureInspectorEntry);
			assertEntryType("total", SliderInspectorEntry);

			// write-only accessors are not supported
			Assert.isNull(findEntry("writeOnly"), "Write-only accessor skipped");
		}

		private function testGuessedLimits():void
		{
			// numbers: a tenth & ten times the value, without clamping
			var ratioEntry:SliderInspectorEntry = findEntry("ratio") as SliderInspectorEntry;
			assertLimits(ratioEntry, 0.2, 20, 0.198, "ratio");
			Assert.isFalse(ratioEntry.isValueClampingEnabled, "Guessed limits not clamped");

			// integers: five times the value on each side
			assertLimits(findEntry("count") as SliderInspectorEntry, -100, 100, 2, "count");

			// unsigned integers: a tenth & ten times the value
			assertLimits(findEntry("amount") as SliderInspectorEntry, 5, 500, 5, "amount");

			// alpha
			assertLimits(findEntry("alpha") as SliderInspectorEntry, 0, 1, 0.05, "alpha");

			// rotation in degrees
			var rotationEntry:SliderInspectorEntry = findEntry("rotation") as SliderInspectorEntry;
			assertLimits(rotationEntry, -180, 180, 5, "rotation");
			Assert.equalsNumber(rotationEntry.getValue(), 90, EPSILON, "Rotation shown in degrees");

			// negative numbers: ten times the value on each side, to cross zero
			assertLimits(findEntry("offset") as SliderInspectorEntry, -50, 50, 1, "offset");

			// numbers which are not finite: default limits
			assertLimits(findEntry("unknown") as SliderInspectorEntry, -100, 100, 2, "unknown");
			assertLimits(findEntry("unlimited") as SliderInspectorEntry, -100, 100, 2, "unlimited");

			// integers: whole steps, limits within the type range
			assertLimits(findEntry("small") as SliderInspectorEntry, -15, 15, 1, "small");
			var smallestEntry:SliderInspectorEntry = findEntry("smallest") as SliderInspectorEntry;
			assertLimits(smallestEntry, int.MIN_VALUE, int.MAX_VALUE, Math.round((Number(int.MAX_VALUE) - int.MIN_VALUE) / 100), "smallest");
			Assert.equalsNumber(smallestEntry.getValue(), int.MIN_VALUE, 0, "Smallest integer value");
			var largestEntry:SliderInspectorEntry = findEntry("largest") as SliderInspectorEntry;
			assertLimits(largestEntry, Math.round(uint.MAX_VALUE / 10), uint.MAX_VALUE, Math.round((uint.MAX_VALUE - Math.round(uint.MAX_VALUE / 10)) / 100), "largest");
			Assert.equalsNumber(largestEntry.getValue(), uint.MAX_VALUE, 0, "Largest unsigned integer value");

			// metadata, with inverted limits
			assertLimits(findEntry("tuned") as SliderInspectorEntry, 1, 3, 0.5, "tuned");
			assertLimits(findEntry("invertedTuned") as SliderInspectorEntry, 1, 3, 0.5, "invertedTuned");

			// read-only accessor
			var totalEntry:SliderInspectorEntry = findEntry("total") as SliderInspectorEntry;
			Assert.isFalse(totalEntry.isEnabled, "Read-only accessor disabled");
			Assert.equalsNumber(totalEntry.getValue(), 4, EPSILON, "Read-only accessor value");
		}

		private function testEditing():void
		{
			(findEntry("flag") as CheckInspectorEntry).check.isSelected = false;
			Assert.isFalse(_object.flag, "Boolean applied");

			var ratioEntry:SliderInspectorEntry = findEntry("ratio") as SliderInspectorEntry;
			ratioEntry.valueTextInput.text = "4";
			ratioEntry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			Assert.equalsNumber(_object.ratio, 4, EPSILON, "Number applied");

			var countEntry:SliderInspectorEntry = findEntry("count") as SliderInspectorEntry;
			countEntry.valueTextInput.text = "-30";
			countEntry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			Assert.equalsInt(_object.count, -30, "Integer applied");

			(findEntry("label") as TextInputInspectorEntry).textInput.text = "changed";
			Assert.isTrue(_object.label == "changed", "String applied: " + _object.label);

			// rotation set in degrees, stored in radians
			(findEntry("rotation") as SliderInspectorEntry).slider.value = -45;
			Assert.equalsNumber(_object.rotation, -Math.PI / 4, EPSILON, "Rotation applied in radians");

			// recognized fields
			Assert.equalsInt((findEntry("tintColor") as ColorInspectorEntry).getColor(), 0x336699, "Color value");
			Assert.isTrue((findEntry("blendMode") as BlendModeInspectorEntry).pickerList.selectedItem.value == _object.blendMode, "Blend mode value");
		}

		private function testMethods():void
		{
			Assert.isNotNull(findActionEntry("Call doAction()"), "Method without parameter");
			Assert.isNull(findActionEntry("Call doActionWith()"), "Method with parameters skipped");
			Assert.isNull(findActionEntry("Call dispose()"), "Ignored method skipped");

			// members sorted by name, then the methods sorted by name
			var memberTitles:Array = [];
			var methodLabels:Array = [];
			for each (var entry:DisplayObject in _panel.body.entries)
			{
				if (entry is ActionInspectorEntry)
					methodLabels.push((entry as ActionInspectorEntry).actionButton.label);
				else
					Assert.equalsInt(methodLabels.length, 0, "Member after the methods: " + (entry as InspectorEntry).title);

				if (entry is InspectorEntry && !(entry is ActionInspectorEntry))
					memberTitles.push((entry as InspectorEntry).title);
			}

			Assert.isTrue(memberTitles.join() == memberTitles.concat().sort(Array.CASEINSENSITIVE).join(), "Members sorted: " + memberTitles.join());
			Assert.isTrue(methodLabels.join() == "Call animate(),Call doAction()", "Methods sorted: " + methodLabels.join());

			findActionEntry("Call doAction()").actionButton.dispatchEventWith(Event.TRIGGERED);
			Assert.equalsInt(_object.actionCalls, 1, "Method called");
		}

		private function testReferences():void
		{
			Assert.isFalse((findEntry("missing") as ObjectReferenceInspectorEntry).inspectButton.isEnabled, "Null reference not inspectable");

			// navigation to a referenced object
			(findEntry("child") as ObjectReferenceInspectorEntry).inspectButton.dispatchEventWith(Event.TRIGGERED);
			Assert.isTrue(_panel.object == _object.child, "Referenced object inspected");
			Assert.isTrue(_panel.title == "[Object]", "Referenced object title: " + _panel.title);

			_panel.object = _object;
			Assert.isTrue(_panel.object == _object, "Object inspected again");

			// navigation to a texture, writable or read-only
			for each (var textureMember:String in ["texture", "readOnlyTexture"])
			{
				(findEntry(textureMember) as TextureInspectorEntry).inspectButton.dispatchEventWith(Event.TRIGGERED);
				Assert.isTrue(_panel.object == _object.texture, "Texture inspected from '" + textureMember + "'");

				_panel.object = _object;
			}
		}

		private function testRefresh():void
		{
			_object.ratio = 7;
			_object.flag = true;
			_panel.updateEntries();
			Assert.equalsNumber((findEntry("ratio") as SliderInspectorEntry).getValue(), 7, EPSILON, "Refreshed number");
			Assert.isTrue((findEntry("flag") as CheckInspectorEntry).check.isSelected, "Refreshed boolean");
		}

		private function testClosing():void
		{
			_panel.close();
			Assert.isNull(_panel.object, "No object after closing");
			Assert.isNull(_panel.parent, "Panel removed after closing");
			Assert.equalsInt(_panel.body.entries.length, 0, "Entries removed after closing");
		}

		private function testNoObject():void
		{
			// inspecting no object hides the panel
			_panel.object = _object;
			_panel.object = null;
			Assert.isNull(_panel.object, "No object inspected");
			Assert.isNull(_panel.parent, "Panel hidden without object");
			Assert.isTrue(_panel.title == "", "No title without object: " + _panel.title);
			Assert.equalsInt(_panel.body.entries.length, 0, "No entries without object");
		}

		private function testFailingMembers():void
		{
			var failingObject:FailingObject = new FailingObject();
			try
			{
				// a member which cannot be read is shown with the reason, the others are inspected
				_panel.object = failingObject;
				var unreadableEntry:LabelInspectorEntry = findEntry("unreadable") as LabelInspectorEntry;
				Assert.isNotNull(unreadableEntry, "Unreadable member shown as a label");
				Assert.isTrue(unreadableEntry.valueLabel.text.indexOf("Unreadable member") != -1, "Read error shown: " + unreadableEntry.valueLabel.text);
				Assert.isTrue(findEntry("plain") is SliderInspectorEntry, "Other members inspected");

				// a member which cannot be read anymore keeps its last value
				var unstableEntry:SliderInspectorEntry = findEntry("unstable") as SliderInspectorEntry;
				failingObject.unstableValue = 3;
				_panel.updateEntries();
				Assert.equalsNumber(unstableEntry.getValue(), 3, 0, "Unstable member refreshed");
				failingObject.areReadsFailing = true;
				_panel.updateEntries();
				Assert.equalsNumber(unstableEntry.getValue(), 3, 0, "Last value kept when the member cannot be read");

				// a rejected value is not kept by the entry
				var rejectingEntry:SliderInspectorEntry = findEntry("rejecting") as SliderInspectorEntry;
				rejectingEntry.valueTextInput.text = "9";
				rejectingEntry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
				Assert.equalsNumber(failingObject.rejectingValue, 5, 0, "Rejected value not applied");
				Assert.equalsNumber(rejectingEntry.getValue(), 5, 0, "Entry back to the value of the object");
			}
			finally
			{
				_panel.close();
			}
		}

		private function testStageMembers():void
		{
			try
			{
				// the transformations of the stage cannot be set
				_panel.object = Starling.current.stage;
				for each (var fieldName:String in ["x", "y", "width", "height", "scale", "scaleX", "scaleY", "rotation", "skewX", "skewY"])
				{
					var entry:SliderInspectorEntry = findEntry(fieldName) as SliderInspectorEntry;
					Assert.isNotNull(entry, "Stage member '" + fieldName + "' inspected");
					Assert.isFalse(entry.isEnabled, "Stage member '" + fieldName + "' read-only");
				}

				// its other members can
				Assert.isTrue((findEntry("stageWidth") as SliderInspectorEntry).isEnabled, "Stage width editable");
			}
			finally
			{
				_panel.close();
			}
		}

		private function testOtherPanel():void
		{
			var otherPanel:ObjectInspectorPanel = new ObjectInspectorPanel();
			try
			{
				// another panel shows itself, not the singleton
				otherPanel.object = _object;
				Assert.isTrue(otherPanel.parent == InspectorConfiguration.ROOT_LAYER, "Other panel shown");
				Assert.isNull(_panel.parent, "Singleton not shown by another panel");

				// navigation to a referenced object stays in the other panel
				(findEntryIn(otherPanel, "child") as ObjectReferenceInspectorEntry).inspectButton.dispatchEventWith(Event.TRIGGERED);
				Assert.isTrue(otherPanel.object == _object.child, "Referenced object inspected by the other panel");
				Assert.isNull(_panel.object, "Singleton not inspecting the referenced object");
			}
			finally
			{
				otherPanel.removeFromParent(true);
			}
		}

		private function testDisplayObjectOverlay():void
		{
			var scene:Sprite = new Sprite();
			var quad:Quad = new Quad(40, 30);
			quad.x = 10;
			quad.y = 20;
			scene.addChild(quad);
			InspectorConfiguration.ROOT_LAYER.parent.addChildAt(scene, 0);

			try
			{
				_panel.object = quad;

				// bounds of the object in the root layer space
				var overlay:BorderedRectangle = findChildOfType(InspectorConfiguration.ROOT_LAYER, BorderedRectangle) as BorderedRectangle;
				Assert.isNotNull(overlay, "Overlay added to the root layer");
				Assert.equalsNumber(overlay.x, 10, EPSILON, "Overlay x");
				Assert.equalsNumber(overlay.y, 20, EPSILON, "Overlay y");
				Assert.equalsNumber(overlay.width, 40, EPSILON, "Overlay width");
				Assert.equalsNumber(overlay.height, 30, EPSILON, "Overlay height");
				Assert.isFalse(overlay.touchable, "Overlay not touchable");
				assertOverlayBelowPanel(overlay, "after inspection");

				// the overlay follows the object, below the panel
				quad.x = 50;
				_panel.advanceTime(0);
				Assert.equalsNumber(overlay.x, 50, EPSILON, "Overlay x after the object moved");
				assertOverlayBelowPanel(overlay, "after an update");

				// hidden while the object is off stage
				quad.removeFromParent();
				_panel.advanceTime(0);
				Assert.isNull(overlay.parent, "Overlay removed while the object is off stage");
				scene.addChild(quad);
				_panel.advanceTime(0);
				Assert.isTrue(overlay.parent == InspectorConfiguration.ROOT_LAYER, "Overlay back with the object");

				// removed with the panel, back with it
				_panel.removeFromParent();
				Assert.isNull(overlay.parent, "Overlay removed with the panel");
				InspectorConfiguration.ROOT_LAYER.addChild(_panel);
				Assert.isTrue(overlay.parent == InspectorConfiguration.ROOT_LAYER, "Overlay back with the panel");
				assertOverlayBelowPanel(overlay, "after the panel is back");

				// no overlay for an object which is not a display object
				_panel.object = _object;
				Assert.isNull(overlay.parent, "No overlay for other objects");
				_panel.object = quad;

				_panel.close();
				Assert.isNull(overlay.parent, "Overlay removed after closing");
			}
			finally
			{
				_panel.close();
				scene.removeFromParent(true);
			}
		}

		private function testDisposal():void
		{
			var quad:Quad = new Quad(10, 10);
			InspectorConfiguration.ROOT_LAYER.parent.addChildAt(quad, 0);

			try
			{
				_panel.object = quad;
				var overlay:BorderedRectangle = findChildOfType(InspectorConfiguration.ROOT_LAYER, BorderedRectangle) as BorderedRectangle;

				// disposal while on stage, as through an ancestor
				_panel.dispose();
				_panel.removeFromParent();
				Assert.isFalse(Starling.juggler.contains(_panel), "Disposed panel no longer animated");
				Assert.isNull(overlay.parent, "Overlay removed with the disposed panel");

				// a new panel replaces the disposed singleton
				var newPanel:ObjectInspectorPanel = ObjectInspectorPanel.instance;
				Assert.isFalse(newPanel == _panel, "New singleton after disposal");
				Assert.isFalse(newPanel.isDisposed, "New singleton not disposed");
				newPanel.object = quad;
				Assert.isTrue(newPanel.object == quad && newPanel.parent == InspectorConfiguration.ROOT_LAYER, "New singleton inspecting");
				newPanel.close();
			}
			finally
			{
				quad.removeFromParent(true);
			}
		}

		//---------------------------------------------------------------------
		//-- Helpers
		//---------------------------------------------------------------------

		private function findEntry(title:String):InspectorEntry
		{
			return findEntryIn(_panel, title);
		}

		private static function findEntryIn(panel:ObjectInspectorPanel, title:String):InspectorEntry
		{
			for each (var entry:DisplayObject in panel.body.entries)
			{
				if (entry is InspectorEntry && (entry as InspectorEntry).title == title)
					return entry as InspectorEntry;
			}

			return null;
		}

		private function findActionEntry(label:String):ActionInspectorEntry
		{
			for each (var entry:DisplayObject in _panel.body.entries)
			{
				if (entry is ActionInspectorEntry && (entry as ActionInspectorEntry).actionButton.label == label)
					return entry as ActionInspectorEntry;
			}

			return null;
		}

		private function assertEntryType(title:String, type:Class):void
		{
			var entry:InspectorEntry = findEntry(title);
			Assert.isNotNull(entry, "Entry '" + title + "' found");
			Assert.isTrue(entry is type, "Entry '" + title + "' type: " + entry);
		}

		private static function assertLimits(entry:SliderInspectorEntry, min:Number, max:Number, step:Number, title:String):void
		{
			Assert.equalsNumber(entry.slider.minimum, min, EPSILON, "Minimum of '" + title + "'");
			Assert.equalsNumber(entry.slider.maximum, max, EPSILON, "Maximum of '" + title + "'");
			Assert.equalsNumber(entry.slider.step, step, EPSILON, "Step of '" + title + "'");
		}

		private function assertOverlayBelowPanel(overlay:DisplayObject, context:String):void
		{
			var layer:DisplayObjectContainer = InspectorConfiguration.ROOT_LAYER;
			Assert.isTrue(layer.getChildIndex(overlay) < layer.getChildIndex(_panel), "Overlay below the panel " + context);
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
