# Unicode data

`DerivedGeneralCategory.txt` is a file of the [Unicode Character Database](https://www.unicode.org/Public/17.0.0/ucd/extracted/DerivedGeneralCategory.txt), version 17.0.0, unchanged. `LICENSE` is its licence, the Unicode License V3. It also applies to the table that the library makes from the file, in the class `JSONPathUnicodeCategories`.

SHA-256 of `DerivedGeneralCategory.txt`: `d62e5bab70ca74f099343f71224fa051cb1fdd61a1ab45c0488c44cfc0b6102e`

The regular expressions of the functions `match` and `search` need the general category of each character, for `\p{Lu}` for example. The table of Pharo is not used: it depends on the version of Pharo, and leaves out many characters in Pharo 13 and 14.

To use a newer version of Unicode, replace the file, evaluate `JSONPathUnicodeData updateLibrary` in an image that loaded the tests, and commit the changed class. A test checks that the file and the table agree.
