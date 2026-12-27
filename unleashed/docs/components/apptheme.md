# TAppTheme

Puts a color theme on every window of the application, native controls included, and keeps it on the windows made later. One per application, a second one raises as it applies, and the designer refuses a second one on a form; dropped on the main form it takes effect as the form loads. At design time it changes nothing, the designed forms keep the stock look.

- Palette page: Unleashed: Input
- Unit: `apptheme.pas`
- Ancestor: `TComponent`

## Usage

```pascal
procedure TForm1.FormCreate(Sender: TObject);
begin
  // one per application, dropped on the main form or made here
  var theme := TAppTheme.Create(Self);
  theme.Preset := tpOcean;
  theme.Effects.HoverStrength := 30;
  theme.Shift.Lightness := -10;
  theme.OnChange := @themeChange;
end;

procedure TForm1.themeChange(Sender: TObject);
begin
  Caption := if TAppTheme.Instance.IsDark then 'dark' else 'light';
end;
```

## Properties

| Property | Type | Default | Notes |
|---|---|---|---|
| `Active` | `boolean` | `true` | false keeps the stock look whatever the preset says |
| `Preset` | `TThemePreset` | `tpSystem` | tpNone keeps the stock look of the widgetset; tpSystem picks the light or the dark look after the desktop setting; tpCustom shows a saved theme of Themes, or the look of Custom while nothing is saved |
| `Custom` | `TThemeColors` |  | the custom look without a name, shown by tpCustom while Themes is empty and kept while a preset is on screen; a change starts from the look on screen |
| `Themes` | `TNamedThemes` |  | the custom looks saved under a name; the theme editor adds them, a TThemeSwitch offers them next to the presets |
| `Theme` | `string` |  | the name of the saved theme tpCustom shows; setting it puts that theme on screen. Empty or unknown, tpCustom shows the first saved theme |
| `IconFit` | `TIconFitting` |  |  |
| `Effects` | `TThemeEffectSettings` |  |  |
| `Shift` | `TThemeShift` |  |  |
| `Scrolling` | `TThemeScrolling` |  | the wheel settings hold whatever the preset, Active included |
| `Rendering` | `TThemeRendering` |  |  |

## Events

| Event | Handler | Notes |
|---|---|---|
| `OnChange` | `procedure(Sender: TObject)` | after the look on screen changed |

## Runtime

Available in code, not in the Object Inspector.

| Method | Notes |
|---|---|
| `Apply` | puts the current choice on screen; runs by itself after every change |
| `Palette: TPalette` | the palette the current choice resolves to; the system colors for tpNone |
| `IsDark: boolean` | the look on screen is dark |
| `currentTheme: TNamedTheme` | the saved theme tpCustom shows: the one Theme names, else the first one; nil while nothing is saved |
| `Supported: boolean` | the widgetset has a theme engine; elsewhere only the icons are fitted |
| `Instance: TAppTheme` | the one instance of the application, nil before it is created |
| `AddHandlerChange(handler: TNotifyEvent)` | a handler called after every change of the choice, next to OnChange; in the designer too, where the look on screen stays the stock one |
| `RemoveHandlerChange(handler: TNotifyEvent)` |  |

## Companion classes

### `TThemeColors`

The seed of a custom look; a change switches the owner to tpCustom.

| Property | Type | Default | Notes |
|---|---|---|---|
| `Surface` | `TColor` |  | forms, panels, buttons and tool bars |
| `Text` | `TColor` |  | text on the surface and in windows |
| `Accent` | `TColor` |  | the selection |
| `Link` | `TColor` |  | links and the strip of the active tab |
| `Mark` | `TColor` |  | a changed or unsaved item |
| `FieldLightness` | `integer` |  | lightness of the fields (edits, lists, pages) against the surface in percent points: positive brighter, negative deeper |
| `HoverStrength` | `integer` |  | the same value as Effects.HoverStrength, read from the forms saved with it here; not stored |

| Property | Type | Notes |
|---|---|---|
| `Seed` | `TThemeSeed` |  |

### `TNamedTheme`

A custom look saved under a name: its colors and the moves of the whole look. The theme editor (a double click on the `TAppTheme`) saves the look on screen under the name typed there, so a project holds as many themes as it needs.

| Property | Type | Default | Notes |
|---|---|---|---|
| `Name` | `string` |  | what TAppTheme.Theme and the items of a TThemeSwitch call the theme |
| `Surface` | `TColor` |  | forms, panels, buttons and tool bars |
| `Text` | `TColor` |  | text on the surface and in windows |
| `Accent` | `TColor` |  | the selection |
| `Link` | `TColor` |  | links and the strip of the active tab |
| `Mark` | `TColor` |  | a changed or unsaved item |
| `FieldLightness` | `integer` |  | lightness of the fields (edits, lists, pages) against the surface in percent points: positive brighter, negative deeper |
| `Hue` | `integer` | `0` | the whole look turned on the hue wheel, in degrees |
| `Saturation` | `integer` | `0` | the whole look more or less colorful, in percent points |
| `Lightness` | `integer` | `0` | the whole look lighter or darker, in percent points; the text keeps its lightness |

| Property | Type | Notes |
|---|---|---|
| `Seed` | `TThemeSeed` |  |

| Method | Notes |
|---|---|
| `Palette: TPalette` | the palette the theme grows into |

### `TNamedThemes`

| Method | Notes |
|---|---|
| `Add: TNamedTheme` | a new theme at the end |
| `find(const name: string): TNamedTheme` | the theme of the name, nil without one; the case of the letters does not count |
| `uniqueName(const base: string): string` | a name no theme carries yet: the base, then the base with 2, 3 and so on |

### `TIconFitting`

How the icons of the application are fitted to the surface they sit on.

| Property | Type | Default | Notes |
|---|---|---|---|
| `Enabled` | `boolean` | `true` | off, the icons are shown as they are |
| `Strength` | `integer` | `100` | share of the lightness remap applied on a dark surface |
| `MinContrast` | `integer` | `30` | the icons stay at least this far above a dark surface |
| `MaxLightness` | `integer` | `88` | the icons stay at most this light on a dark surface |
| `DisabledContrast` | `integer` | `45` | contrast a disabled icon keeps to the surface |
| `DisabledSaturation` | `integer` | `40` | color a disabled icon keeps |

| Property | Type | Notes |
|---|---|---|
| `Fit` | `TIconFit` |  |

### `TThemeEffectSettings`

The feedback the controls paint on top of the palette.

| Property | Type | Default | Notes |
|---|---|---|---|
| `HoverStrength` | `integer` | `20` | how strongly the controls answer the mouse, 0 to 100: 20 is the look of the theme, more goes further, 0 leaves them still and only menus answer. Works on every preset and on a custom look |
| `Hover` | `boolean` |  | HoverStrength above zero, read from the forms saved with it: off sets the strength to zero, on brings a zero back to 20; not stored |
| `Active` | `boolean` | `true` | the focused control shows the focus on its border; off, a control looks the same with and without the focus |

| Property | Type | Notes |
|---|---|---|
| `Effects` | `TThemeEffects` |  |

### `TThemeShift`

The whole look moved: turned on the hue wheel, more or less colorful, lighter or darker; works on the presets as well as on a custom look.

| Property | Type | Default | Notes |
|---|---|---|---|
| `Hue` | `integer` | `0` | degrees on the hue wheel |
| `Saturation` | `integer` | `0` | percent points |
| `Lightness` | `integer` | `0` | percent points; the text keeps its lightness |

### `TThemeScrolling`

How the mouse wheel moves the scroll boxes and the scrolling forms of the application.

| Property | Type | Default | Notes |
|---|---|---|---|
| `Speed` | `integer` | `100` | percent of the pace; at 100 a notch moves ten steps of the scroll bar |
| `Smooth` | `boolean` | `true` | the content glides to the new position instead of jumping |
| `GlideTime` | `integer` | `150` | milliseconds of the glide |

### `TThemeRendering`

How the controls of this package draw: the smoothing of their shapes and the quality of their text. The text quality can go onto every form of the application, so the native controls draw their text the same way.

| Property | Type | Default | Notes |
|---|---|---|---|
| `ShapeAntialiasing` | `TShapeAntialiasing` | `aaHigh` | the shapes painted at a multiple of their size and shrunk: off, 2x, 3x, 4x |
| `TextQuality` | `TFontQuality` | `fqDefault` | the text of the controls; fqDefault keeps the system setting |
| `TextQualityEverywhere` | `boolean` | `false` | the text quality goes onto the font of every form, the native controls included |

## Types

| Type | Values | Notes |
|---|---|---|
| `TThemePreset` | `tpNone`, `tpSystem`, `tpLight`, `tpDark`, `tpOcean`, `tpFrost`, `tpPaper`, `tpEmber`, `tpMidnight`, `tpDusk`, `tpCustom` | tpNone keeps the stock look of the widgetset; tpSystem picks the light or the dark look after the desktop setting; tpCustom shows a saved theme of Themes, or the look of Custom while nothing is saved |

## In pictures

**The bar of the demo application that drives its TAppTheme: the preset, the focus ring effect, smooth wheel scrolling and its speed, the shift of hue, saturation and lightness, the lightness of the fields, the hover strength, the shape antialiasing and the text quality.**

![TAppTheme](img/apptheme_0.png)
