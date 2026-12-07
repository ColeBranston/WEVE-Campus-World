-- Room-number signs for ACEB (WEVE-9), made by tools/room_signs_ocr.py from the red room labels on the
-- Facilities floor plans (sheets SEB-02 to SEB-05). {level, x, z, "number", wx, wz}: the sign hangs on the
-- wall in plan direction (wx, wz) from cell (x, z), on the corridor side beside the room's door.
-- OCR can misread a label: check against the plans before release.
return {
  {2, 83, 21, "1432", -1, 0},
  {2, 103, 20, "1440A", 1, 0},
  {2, 129, 33, "1450", -1, 0},
  {3, 25, 14, "2410", 0, 1},
  {3, 29, 27, "2405E", 0, 1},
  {3, 90, 10, "2435", 0, 1},
  {3, 92, 24, "2440", 0, 1},
  {3, 114, 30, "2459", 0, -1},
  {4, 29, 6, "3405", -1, 0},
  {4, 32, 29, "3400", -1, 0},
  {4, 81, 28, "3451", 1, 0},
  {4, 103, 32, "3455", 0, 1},
  {4, 110, 8, "3433", -1, 0},
  {4, 110, 8, "3435", -1, 0},
  {4, 124, 14, "3440", -1, 0},
  {5, 8, 19, "4400", 1, 0},
  {5, 29, 8, "4405", -1, 0},
  {5, 94, 32, "4459", 0, 1},
}
