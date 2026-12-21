//! Conversions between Godot and `soukoban` types.

use godot::prelude::*;
use soukoban::prelude::*;

/// A trait for converting a `soukoban` value to its Godot representation.
pub trait ToGodot {
    /// The resulting Godot type.
    type Output;

    /// Converts the given value to the corresponding Godot value.
    fn to_godot(self) -> Self::Output;
}

impl ToGodot for Point {
    type Output = Vector2i;

    fn to_godot(self) -> Self::Output {
        Vector2i::new(self.x, self.y)
    }
}

/// A trait for converting a Godot value to its `soukoban` representation.
pub trait ToSoukoban {
    /// The resulting `soukoban` type.
    type Output;

    /// Converts the given value to the corresponding `soukoban` value.
    fn to_soukoban(self) -> Self::Output;
}

impl ToSoukoban for Vector2i {
    type Output = Point;

    fn to_soukoban(self) -> Self::Output {
        Point::new(self.x, self.y)
    }
}
