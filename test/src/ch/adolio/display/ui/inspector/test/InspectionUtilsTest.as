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
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import ch.adolio.utils.InspectionUtils;
	import starling.display.Quad;
	import starling.display.Sprite;

	public class InspectionUtilsTest implements ITest
	{
		public function execute():void
		{
			testFindObjectName();
			testIsNullOrEmpty();
			testClamp();
			testIsChildOf();
			testFormatNumber();
			testFitting();
		}

		private function testFitting():void
		{
			var quad:Quad = new Quad(40, 20);

			// fitting the width of a wider object, then the height of a taller one
			InspectionUtils.fitTo(quad, 100, 100);
			Assert.isTrue(quad.width == 100 && quad.height == 50, "Wide object fitting the width: " + quad.width + "x" + quad.height);
			InspectionUtils.fitTo(quad, 300, 25);
			Assert.isTrue(quad.width == 50 && quad.height == 25, "Wide object fitting the height: " + quad.width + "x" + quad.height);

			// fitting a single side
			InspectionUtils.fitTo(quad, 80, Number.POSITIVE_INFINITY);
			Assert.isTrue(quad.width == 80 && quad.height == 40, "Width only: " + quad.width + "x" + quad.height);
			InspectionUtils.scaleToWidth(quad, 20);
			Assert.isTrue(quad.width == 20 && quad.height == 10, "Scaled to a width: " + quad.width + "x" + quad.height);
			InspectionUtils.scaleToHeight(quad, 30);
			Assert.isTrue(quad.width == 60 && quad.height == 30, "Scaled to a height: " + quad.width + "x" + quad.height);
			quad.dispose();

			// objects without width or height have no ratio to keep: left as they are
			var flat:Sprite = createFlatSprite(false);
			InspectionUtils.scaleToHeight(flat, 20);
			Assert.isTrue(flat.width == 10 && flat.height == 0, "Object without height left as it is: " + flat.width + "x" + flat.height);
			InspectionUtils.fitTo(flat, 20, Number.POSITIVE_INFINITY);
			Assert.isTrue(flat.width == 10 && flat.height == 0, "Object without height left as it is when fitted: " + flat.width + "x" + flat.height);
			flat.dispose();

			var thin:Sprite = createFlatSprite(true);
			InspectionUtils.scaleToWidth(thin, 20);
			Assert.isTrue(thin.width == 0 && thin.height == 10, "Object without width left as it is: " + thin.width + "x" + thin.height);
			thin.dispose();
		}

		/** Creates a sprite of 10 pixels on one side & none on the other. */
		private static function createFlatSprite(withoutWidth:Boolean):Sprite
		{
			var quad:Quad = new Quad(10, 10);
			if (withoutWidth)
				quad.scaleX = 0;
			else
				quad.scaleY = 0;

			var sprite:Sprite = new Sprite();
			sprite.addChild(quad);
			return sprite;
		}

		private function testFormatNumber():void
		{
			Assert.isTrue(InspectionUtils.formatNumber(10 / 3, 1) == "3.3", "Rounded down: " + InspectionUtils.formatNumber(10 / 3, 1));
			Assert.isTrue(InspectionUtils.formatNumber(2 / 3, 2) == "0.67", "Rounded up: " + InspectionUtils.formatNumber(2 / 3, 2));
			Assert.isTrue(InspectionUtils.formatNumber(2, 1) == "2", "No trailing zero: " + InspectionUtils.formatNumber(2, 1));
			Assert.isTrue(InspectionUtils.formatNumber(-1.25, 0) == "-1", "Whole number: " + InspectionUtils.formatNumber(-1.25, 0));
		}

		private function testFindObjectName():void
		{
			var quad:Quad = new Quad(1, 1);
			Assert.isTrue(InspectionUtils.findObjectName(quad) == "[Quad]", "Unnamed display object: " + InspectionUtils.findObjectName(quad));

			quad.name = "A quad";
			Assert.isTrue(InspectionUtils.findObjectName(quad) == "A quad [Quad]", "Named display object: " + InspectionUtils.findObjectName(quad));

			Assert.isTrue(InspectionUtils.findObjectName(new Object()) == "[Object]", "Object: " + InspectionUtils.findObjectName(new Object()));
			Assert.isTrue(InspectionUtils.findObjectName(new InspectedObject()) == "[InspectedObject]", "Packaged class: " + InspectionUtils.findObjectName(new InspectedObject()));

			quad.dispose();
		}

		private function testIsNullOrEmpty():void
		{
			Assert.isTrue(InspectionUtils.isNullOrEmpty(null), "null string");
			Assert.isTrue(InspectionUtils.isNullOrEmpty(""), "Empty string");
			Assert.isFalse(InspectionUtils.isNullOrEmpty("a"), "Non-empty string");
		}

		private function testClamp():void
		{
			Assert.equalsNumber(InspectionUtils.clamp(0.5, 0, 1), 0.5, 0, "Value within the range");
			Assert.equalsNumber(InspectionUtils.clamp(5, 0, 1), 1, 0, "Value above the range");
			Assert.equalsNumber(InspectionUtils.clamp(-5, 0, 1), 0, 0, "Value below the range");
			Assert.equalsNumber(InspectionUtils.clamp(1, 0, 1), 1, 0, "Inclusive max");
			Assert.equalsNumber(InspectionUtils.clamp(0, 0, 1), 0, 0, "Inclusive min");
		}

		private function testIsChildOf():void
		{
			var root:Sprite = new Sprite();
			var child:Sprite = new Sprite();
			var grandChild:Quad = new Quad(1, 1);
			var other:Quad = new Quad(1, 1);
			root.addChild(child);
			child.addChild(grandChild);

			Assert.isTrue(InspectionUtils.isChildOf(root, child), "Direct child");
			Assert.isTrue(InspectionUtils.isChildOf(root, grandChild), "Nested child");
			Assert.isFalse(InspectionUtils.isChildOf(child, root), "Parent is not a child");
			Assert.isFalse(InspectionUtils.isChildOf(root, root), "An object is not its own child");
			Assert.isFalse(InspectionUtils.isChildOf(root, other), "Unrelated object");
			Assert.isFalse(InspectionUtils.isChildOf(grandChild, other), "Non-container parent");

			root.dispose();
			other.dispose();
		}
	}
}
