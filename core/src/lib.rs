// The nominal fiducials are (20,20) and (80,20) mm.
// Complex multiplication maps their baseline to the measured baseline.
#[no_mangle]
pub extern "C" fn coordinate(axis: i32, ax: f64, ay: f64, bx: f64, by: f64, x: f64, y: f64) -> f64 {
    let u = (bx - ax) / 60.0;
    let v = (by - ay) / 60.0;
    if ![ax, ay, bx, by, x, y].iter().all(|n| n.is_finite()) || u * u + v * v < 1e-16 {
        return f64::NAN;
    }
    match axis {
        0 => ax + u * (x - 20.0) - v * (y - 20.0),
        1 => ay + v * (x - 20.0) + u * (y - 20.0),
        _ => f64::NAN,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn rotated_scaled_translated() {
        assert_eq!(coordinate(0, 10., 5., 10., 125., 50., 40.), -30.);
        assert_eq!(coordinate(1, 10., 5., 10., 125., 50., 40.), 65.);
    }
    #[test]
    fn coincident_marks_are_invalid() {
        assert!(coordinate(0, 5., 5., 5., 5., 50., 40.).is_nan());
    }
}
