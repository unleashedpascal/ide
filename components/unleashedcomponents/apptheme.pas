{ Part of the Unleashed Pascal IDE
  Copyright (c) 2026 Unleashed Pascal Contributors <https://unleashedpascal.org>
  License: MPL-2.0

  This Source Code Form is subject to the terms of the Mozilla Public License,
  v. 2.0. If a copy of the MPL was not distributed with this file, You can
  obtain one at https://mozilla.org/MPL/2.0/.

  These notices must be kept in copies and modified versions (MPL-2.0 sec. 3.1);
  add yours below. }

unit AppTheme;

{$mode unleashed}

interface

uses
  Classes, SysUtils, Graphics, Forms, LazMethodList, ThemesPalette, ThemesSeed, ThemesIcons, ControlPaint;

type
  // tpNone keeps the stock look of the widgetset; tpSystem picks the light or
  // the dark look after the desktop setting; tpCustom shows a saved theme of
  // Themes, or the look of Custom while nothing is saved
  TThemePreset = (tpNone, tpSystem, tpLight, tpDark, tpOcean, tpFrost, tpPaper, tpEmber, tpMidnight, tpDusk, tpCustom);

  TAppTheme = class;

  { TThemeColors }

  // the seed of a custom look; a change switches the owner to tpCustom
  TThemeColors = class(TPersistent)
  private
    FOwner: TAppTheme;
    FSeed: TThemeSeed;
    function getColor(index: integer): TColor;
    procedure setColor(index: integer; value: TColor);
    function getShift(index: integer): integer;
    procedure setShift(index: integer; value: integer);
    procedure setSeed(const value: TThemeSeed);
  public
    constructor Create(owner: TAppTheme);
    procedure Assign(Source: TPersistent); override;
    property Seed: TThemeSeed read FSeed write setSeed;
  published
    // forms, panels, buttons and tool bars
    property Surface: TColor index 0 read getColor write setColor;
    // text on the surface and in windows
    property Text: TColor index 1 read getColor write setColor;
    // the selection
    property Accent: TColor index 2 read getColor write setColor;
    // links and the strip of the active tab
    property Link: TColor index 3 read getColor write setColor;
    // a changed or unsaved item
    property Mark: TColor index 4 read getColor write setColor;
    // lightness of the fields (edits, lists, pages) against the surface in
    // percent points: positive brighter, negative deeper
    property FieldLightness: integer index 0 read getShift write setShift;
    // the same value as Effects.HoverStrength, read from the forms saved
    // with it here
    property HoverStrength: integer index 1 read getShift write setShift stored false;
  end;

  { TIconFitting }

  // how the icons of the application are fitted to the surface they sit on
  TIconFitting = class(TPersistent)
  private
    FOwner: TAppTheme;
    FFit: TIconFit;
    function getValue(index: integer): integer;
    procedure setValue(index: integer; value: integer);
    procedure setEnabled(value: boolean);
  public
    constructor Create(owner: TAppTheme);
    procedure Assign(Source: TPersistent); override;
    property Fit: TIconFit read FFit write FFit;
  published
    property Enabled: boolean read FFit.Enabled write setEnabled default true;
    // share of the lightness remap applied on a dark surface
    property Strength: integer index 0 read getValue write setValue default 100;
    // the icons stay at least this far above a dark surface
    property MinContrast: integer index 1 read getValue write setValue default 30;
    // the icons stay at most this light on a dark surface
    property MaxLightness: integer index 2 read getValue write setValue default 88;
    // contrast a disabled icon keeps to the surface
    property DisabledContrast: integer index 3 read getValue write setValue default 45;
    // color a disabled icon keeps
    property DisabledSaturation: integer index 4 read getValue write setValue default 40;
  end;

  { TThemeEffectSettings }

  // the feedback the controls paint on top of the palette
  TThemeEffectSettings = class(TPersistent)
  private
    FOwner: TAppTheme;
    FEffects: TThemeEffects;
    FHoverStrength: integer;
    function getHover: boolean;
    procedure setHover(value: boolean);
    procedure setHoverStrength(value: integer);
    procedure setActive(value: boolean);
  public
    constructor Create(owner: TAppTheme);
    procedure Assign(Source: TPersistent); override;
    property Effects: TThemeEffects read FEffects write FEffects;
  published
    // how strongly the controls answer the mouse, 0 to 100: 20 is the look
    // of the theme, more goes further, 0 leaves them still and only menus
    // answer. Works on every preset and on a custom look
    property HoverStrength: integer read FHoverStrength write setHoverStrength default 20;
    // HoverStrength above zero, read from the forms saved with it: off sets
    // the strength to zero, on brings a zero back to 20
    property Hover: boolean read getHover write setHover stored false;
    // the focused control shows the focus on its border; off, a control looks the same
    // with and without the focus
    property Active: boolean read FEffects.Active write setActive default true;
  end;

  { TThemeShift }

  // the whole look moved: turned on the hue wheel, more or less colorful,
  // lighter or darker; works on the presets as well as on a custom look
  TThemeShift = class(TPersistent)
  private
    FOwner: TAppTheme;
    FHue, FSaturation, FLightness: integer;
    procedure setValue(index: integer; value: integer);
  public
    constructor Create(owner: TAppTheme);
    procedure Assign(Source: TPersistent); override;
  published
    // degrees on the hue wheel
    property Hue: integer index 0 read FHue write setValue default 0;
    // percent points
    property Saturation: integer index 1 read FSaturation write setValue default 0;
    // percent points; the text keeps its lightness
    property Lightness: integer index 2 read FLightness write setValue default 0;
  end;

  { TThemeScrolling }

  // how the mouse wheel moves the scroll boxes and the scrolling forms of
  // the application
  TThemeScrolling = class(TPersistent)
  private
    FOwner: TAppTheme;
    FSpeed, FGlideTime: integer;
    FSmooth: boolean;
    procedure setSpeed(value: integer);
    procedure setSmooth(value: boolean);
    procedure setGlideTime(value: integer);
  public
    constructor Create(owner: TAppTheme);
    procedure Assign(Source: TPersistent); override;
  published
    // percent of the pace; at 100 a notch moves ten steps of the scroll bar
    property Speed: integer read FSpeed write setSpeed default 100;
    // the content glides to the new position instead of jumping
    property Smooth: boolean read FSmooth write setSmooth default true;
    // milliseconds of the glide
    property GlideTime: integer read FGlideTime write setGlideTime default 150;
  end;

  { TThemeRendering }

  // how the controls of this package draw: the smoothing of their shapes and
  // the quality of their text. The text quality can go onto every form of
  // the application, so the native controls draw their text the same way
  TThemeRendering = class(TPersistent)
  private
    FOwner: TAppTheme;
    FShapes: TShapeAntialiasing;
    FTextQuality: TFontQuality;
    FEverywhere: boolean;
    procedure setShapes(value: TShapeAntialiasing);
    procedure setTextQuality(value: TFontQuality);
    procedure setEverywhere(value: boolean);
  public
    constructor Create(owner: TAppTheme);
    procedure Assign(Source: TPersistent); override;
  published
    // the shapes painted at a multiple of their size and shrunk: off, 2x, 3x, 4x
    property ShapeAntialiasing: TShapeAntialiasing read FShapes write setShapes default aaHigh;
    // the text of the controls; fqDefault keeps the system setting
    property TextQuality: TFontQuality read FTextQuality write setTextQuality default fqDefault;
    // the text quality goes onto the font of every form, the native controls included
    property TextQualityEverywhere: boolean read FEverywhere write setEverywhere default false;
  end;

  { TNamedTheme }

  // a custom look saved under a name: its colors and the moves of the whole look
  TNamedTheme = class(TCollectionItem)
  private
    FName: string;
    FSeed: TThemeSeed;
    FHue, FSaturation, FLightness: integer;
    function getColor(index: integer): TColor;
    procedure setColor(index: integer; value: TColor);
    function getMove(index: integer): integer;
    procedure setMove(index: integer; value: integer);
    procedure setName(const value: string);
    procedure setSeed(const value: TThemeSeed);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(ACollection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
    // the palette the theme grows into
    function Palette: TPalette;
    property Seed: TThemeSeed read FSeed write setSeed;
  published
    // what TAppTheme.Theme and the items of a TThemeSwitch call the theme
    property Name: string read FName write setName;
    // forms, panels, buttons and tool bars
    property Surface: TColor index 0 read getColor write setColor;
    // text on the surface and in windows
    property Text: TColor index 1 read getColor write setColor;
    // the selection
    property Accent: TColor index 2 read getColor write setColor;
    // links and the strip of the active tab
    property Link: TColor index 3 read getColor write setColor;
    // a changed or unsaved item
    property Mark: TColor index 4 read getColor write setColor;
    // lightness of the fields (edits, lists, pages) against the surface in
    // percent points: positive brighter, negative deeper
    property FieldLightness: integer index 0 read getMove write setMove;
    // the whole look turned on the hue wheel, in degrees
    property Hue: integer index 1 read getMove write setMove default 0;
    // the whole look more or less colorful, in percent points
    property Saturation: integer index 2 read getMove write setMove default 0;
    // the whole look lighter or darker, in percent points; the text keeps its lightness
    property Lightness: integer index 3 read getMove write setMove default 0;
  end;

  { TNamedThemes }

  TNamedThemes = class(TOwnedCollection)
  private
    function getItem(index: integer): TNamedTheme;
    procedure setItem(index: integer; value: TNamedTheme);
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(owner: TAppTheme);
    function Add: TNamedTheme;
    // the theme of the name, nil without one; the case of the letters does not count
    function find(const name: string): TNamedTheme;
    // a name no theme carries yet: the base, then the base with 2, 3 and so on
    function uniqueName(const base: string): string;
    property Items[index: integer]: TNamedTheme read getItem write setItem; default;
  end;

  { TAppTheme }

  // puts a color theme on every window of the application, native controls
  // included, and keeps it on the windows made later. One per application,
  // a second one raises as it applies, and the designer refuses a second one
  // on a form; dropped on the main form it takes effect as the form loads.
  // At design time it changes nothing, the designed forms keep the stock look
  TAppTheme = class(TComponent)
  private
    FListeners: TMethodList;
    FActive: boolean;
    FPreset: TThemePreset;
    FCustom: TThemeColors;
    FHasCustom: boolean;
    FThemes: TNamedThemes;
    FTheme: string;
    FIconFit: TIconFitting;
    FEffects: TThemeEffectSettings;
    FShift: TThemeShift;
    FScrolling: TThemeScrolling;
    FRendering: TThemeRendering;
    FOnChange: TNotifyEvent;
    procedure setActive(value: boolean);
    procedure setPreset(value: TThemePreset);
    procedure setCustom(value: TThemeColors);
    procedure setThemes(value: TNamedThemes);
    procedure setTheme(const value: string);
    procedure themesChanged;
    procedure setIconFit(value: TIconFitting);
    procedure setEffects(value: TThemeEffectSettings);
    procedure setShift(value: TThemeShift);
    procedure setScrolling(value: TThemeScrolling);
    procedure setRendering(value: TThemeRendering);
    procedure applyScrolling;
    procedure applyRendering;
    procedure formCreated(Sender: TObject; Form: TCustomForm);
    function customStored: boolean;
    procedure customChanging;
    procedure customChanged;
    procedure iconFitChanged;
    procedure systemChanged;
    // the preset a choice puts on screen; tpSystem resolves to light or dark
    function resolved: TThemePreset;
  protected
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    // puts the current choice on screen; runs by itself after every change
    procedure Apply;
    // the palette the current choice resolves to; the system colors for tpNone
    function Palette: TPalette;
    // the look on screen is dark
    function IsDark: boolean;
    // the saved theme tpCustom shows: the one Theme names, else the first
    // one; nil while nothing is saved
    function currentTheme: TNamedTheme;
    // the widgetset has a theme engine; elsewhere only the icons are fitted
    class function Supported: boolean;
    // the one instance of the application, nil before it is created
    class function Instance: TAppTheme;
    // a handler called after every change of the choice, next to OnChange;
    // in the designer too, where the look on screen stays the stock one
    procedure AddHandlerChange(handler: TNotifyEvent);
    procedure RemoveHandlerChange(handler: TNotifyEvent);
  published
    // false keeps the stock look whatever the preset says
    property Active: boolean read FActive write setActive default true;
    property Preset: TThemePreset read FPreset write setPreset default tpSystem;
    // the custom look without a name, shown by tpCustom while Themes is
    // empty and kept while a preset is on screen; a change starts from the
    // look on screen
    property Custom: TThemeColors read FCustom write setCustom stored customStored;
    // the custom looks saved under a name; the theme editor adds them, a
    // TThemeSwitch offers them next to the presets
    property Themes: TNamedThemes read FThemes write setThemes;
    // the name of the saved theme tpCustom shows; setting it puts that theme
    // on screen. Empty or unknown, tpCustom shows the first saved theme
    property Theme: string read FTheme write setTheme;
    property IconFit: TIconFitting read FIconFit write setIconFit;
    property Effects: TThemeEffectSettings read FEffects write setEffects;
    property Shift: TThemeShift read FShift write setShift;
    // the wheel settings hold whatever the preset, Active included
    property Scrolling: TThemeScrolling read FScrolling write setScrolling;
    property Rendering: TThemeRendering read FRendering write setRendering;
    // after the look on screen changed
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

// the palette of a fixed preset; tpNone, tpSystem and tpCustom give the light one
function presetPalette(preset: TThemePreset): TPalette;
// the name of a preset as a user of the application reads it
function presetCaption(preset: TThemePreset): string;

implementation

uses
  LCLType, LCLIntf, ThemesEngine;

resourcestring
  ERROR_SECOND_THEME = 'This form has %s already. A form takes one TAppTheme, which themes the whole application.';
  CAPTION_CLASSIC = 'Classic';
  CAPTION_SYSTEM = 'System';
  CAPTION_LIGHT = 'Light';
  CAPTION_DARK = 'Dark';
  CAPTION_OCEAN = 'Ocean';
  CAPTION_FROST = 'Frost';
  CAPTION_PAPER = 'Paper';
  CAPTION_EMBER = 'Ember';
  CAPTION_MIDNIGHT = 'Midnight';
  CAPTION_DUSK = 'Dusk';
  CAPTION_CUSTOM = 'Custom';

var
  theInstance: TAppTheme = nil;

function presetCaption(preset: TThemePreset): string;
begin
  match preset of
    tpNone: result := CAPTION_CLASSIC;
    tpSystem: result := CAPTION_SYSTEM;
    tpLight: result := CAPTION_LIGHT;
    tpDark: result := CAPTION_DARK;
    tpOcean: result := CAPTION_OCEAN;
    tpFrost: result := CAPTION_FROST;
    tpPaper: result := CAPTION_PAPER;
    tpEmber: result := CAPTION_EMBER;
    tpMidnight: result := CAPTION_MIDNIGHT;
    tpDusk: result := CAPTION_DUSK;
    _: result := CAPTION_CUSTOM;
  end;
end;

function presetPalette(preset: TThemePreset): TPalette;
begin
  match preset of
    tpDark: result := darkPalette;
    tpOcean: result := oceanPalette;
    tpFrost: result := frostPalette;
    tpPaper: result := paperPalette;
    tpEmber: result := emberPalette;
    tpMidnight: result := midnightPalette;
    tpDusk: result := duskPalette;
    _: result := lightPalette;
  end;
end;

// the colors the widgetset shows right now
function systemPalette: TPalette;
begin
  for var i := 0 to COLOR_ENDCOLORS do result[i] := GetSysColor(i);
  result[COLOR_MARK] := result[COLOR_HIGHLIGHT];
  result[COLOR_HOVER] := result[COLOR_3DLIGHT];
end;

{ TThemeColors }

constructor TThemeColors.Create(owner: TAppTheme);
begin
  inherited Create;
  FOwner := owner;
  FSeed := seedOf(lightPalette);
end;

procedure TThemeColors.Assign(Source: TPersistent);
begin
  if Source is TThemeColors then begin
    FSeed := TThemeColors(Source).FSeed;
    FOwner.customChanged;
  end else inherited Assign(Source);
end;

procedure TThemeColors.setSeed(const value: TThemeSeed);
begin
  FSeed := value;
  FOwner.customChanged;
end;

function TThemeColors.getColor(index: integer): TColor;
begin
  match index of
    0: result := FSeed.Surface;
    1: result := FSeed.Text;
    2: result := FSeed.Accent;
    3: result := FSeed.Link;
    _: result := FSeed.Mark;
  end;
end;

procedure TThemeColors.setColor(index: integer; value: TColor);
begin
  if getColor(index) = value then exit;
  FOwner.customChanging;
  match index of
    0: FSeed.Surface := value;
    1: FSeed.Text := value;
    2: FSeed.Accent := value;
    3: FSeed.Link := value;
    _: FSeed.Mark := value;
  end;
  FOwner.customChanged;
end;

function TThemeColors.getShift(index: integer): integer;
begin
  result := if index = 0 then FSeed.FieldLightness else FOwner.FEffects.FHoverStrength;
end;

procedure TThemeColors.setShift(index: integer; value: integer);
begin
  // the hover strength belongs to every look, so it leaves the preset alone
  if index = 1 then begin
    FOwner.FEffects.HoverStrength := value;
    exit;
  end;
  if FSeed.FieldLightness = value then exit;
  FOwner.customChanging;
  FSeed.FieldLightness := value;
  FOwner.customChanged;
end;

{ TNamedTheme }

constructor TNamedTheme.Create(ACollection: TCollection);
begin
  FSeed := seedOf(lightPalette);
  inherited Create(ACollection);
end;

procedure TNamedTheme.Assign(Source: TPersistent);
begin
  if Source is TNamedTheme then begin
    var src := TNamedTheme(Source);
    FName := src.FName;
    FSeed := src.FSeed;
    FHue := src.FHue;
    FSaturation := src.FSaturation;
    FLightness := src.FLightness;
    Changed(false);
  end else inherited Assign(Source);
end;

function TNamedTheme.GetDisplayName: string;
begin
  result := if FName <> '' then FName else inherited GetDisplayName;
end;

function TNamedTheme.Palette: TPalette;
begin
  result := adjustPalette(buildPalette(FSeed), FHue, FSaturation, FLightness);
end;

procedure TNamedTheme.setName(const value: string);
begin
  if FName = value then exit;
  FName := value;
  Changed(false);
end;

procedure TNamedTheme.setSeed(const value: TThemeSeed);
begin
  FSeed := value;
  Changed(false);
end;

function TNamedTheme.getColor(index: integer): TColor;
begin
  match index of
    0: result := FSeed.Surface;
    1: result := FSeed.Text;
    2: result := FSeed.Accent;
    3: result := FSeed.Link;
    _: result := FSeed.Mark;
  end;
end;

procedure TNamedTheme.setColor(index: integer; value: TColor);
begin
  if getColor(index) = value then exit;
  match index of
    0: FSeed.Surface := value;
    1: FSeed.Text := value;
    2: FSeed.Accent := value;
    3: FSeed.Link := value;
    _: FSeed.Mark := value;
  end;
  Changed(false);
end;

function TNamedTheme.getMove(index: integer): integer;
begin
  match index of
    0: result := FSeed.FieldLightness;
    1: result := FHue;
    2: result := FSaturation;
    _: result := FLightness;
  end;
end;

procedure TNamedTheme.setMove(index: integer; value: integer);
begin
  if getMove(index) = value then exit;
  match index of
    0: FSeed.FieldLightness := value;
    1: FHue := value;
    2: FSaturation := value;
    _: FLightness := value;
  end;
  Changed(false);
end;

{ TNamedThemes }

constructor TNamedThemes.Create(owner: TAppTheme);
begin
  inherited Create(owner, TNamedTheme);
end;

function TNamedThemes.getItem(index: integer): TNamedTheme;
begin
  result := TNamedTheme(inherited Items[index]);
end;

procedure TNamedThemes.setItem(index: integer; value: TNamedTheme);
begin
  inherited Items[index] := value;
end;

function TNamedThemes.Add: TNamedTheme;
begin
  result := TNamedTheme(inherited Add);
end;

function TNamedThemes.find(const name: string): TNamedTheme;
begin
  for var i := 0 to Count-1 do if SameText(Items[i].Name, name) then exit(Items[i]);
  result := nil;
end;

function TNamedThemes.uniqueName(const base: string): string;
begin
  result := base;
  var n := 1;
  while find(result) <> nil do begin
    inc(n);
    result := base+' '+IntToStr(n);
  end;
end;

procedure TNamedThemes.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if Owner is TAppTheme then TAppTheme(Owner).themesChanged;
end;

{ TIconFitting }

constructor TIconFitting.Create(owner: TAppTheme);
begin
  inherited Create;
  FOwner := owner;
  FFit := DefaultIconFit;
end;

procedure TIconFitting.Assign(Source: TPersistent);
begin
  if Source is TIconFitting then begin
    FFit := TIconFitting(Source).FFit;
    FOwner.iconFitChanged;
  end else inherited Assign(Source);
end;

function TIconFitting.getValue(index: integer): integer;
begin
  match index of
    0: result := FFit.Strength;
    1: result := FFit.MinContrast;
    2: result := FFit.MaxLightness;
    3: result := FFit.DisabledContrast;
    _: result := FFit.DisabledSaturation;
  end;
end;

procedure TIconFitting.setValue(index: integer; value: integer);
begin
  if getValue(index) = value then exit;
  match index of
    0: FFit.Strength := value;
    1: FFit.MinContrast := value;
    2: FFit.MaxLightness := value;
    3: FFit.DisabledContrast := value;
    _: FFit.DisabledSaturation := value;
  end;
  FOwner.iconFitChanged;
end;

procedure TIconFitting.setEnabled(value: boolean);
begin
  if FFit.Enabled = value then exit;
  FFit.Enabled := value;
  FOwner.iconFitChanged;
end;

{ TThemeEffectSettings }

constructor TThemeEffectSettings.Create(owner: TAppTheme);
begin
  inherited Create;
  FOwner := owner;
  FEffects := DefaultEffects;
  FHoverStrength := DEFAULT_HOVER;
end;

procedure TThemeEffectSettings.Assign(Source: TPersistent);
begin
  if Source is TThemeEffectSettings then begin
    FEffects := TThemeEffectSettings(Source).FEffects;
    FHoverStrength := TThemeEffectSettings(Source).FHoverStrength;
    FOwner.Apply;
  end else inherited Assign(Source);
end;

function TThemeEffectSettings.getHover: boolean;
begin
  result := FHoverStrength > 0;
end;

procedure TThemeEffectSettings.setHover(value: boolean);
begin
  if getHover = value then exit;
  setHoverStrength(if value then DEFAULT_HOVER else 0);
end;

procedure TThemeEffectSettings.setHoverStrength(value: integer);
begin
  value := if value < 0 then 0 else if value > 100 then 100 else value;
  if FHoverStrength = value then exit;
  FHoverStrength := value;
  FOwner.Apply;
end;

procedure TThemeEffectSettings.setActive(value: boolean);
begin
  if FEffects.Active = value then exit;
  FEffects.Active := value;
  FOwner.Apply;
end;

{ TThemeShift }

constructor TThemeShift.Create(owner: TAppTheme);
begin
  inherited Create;
  FOwner := owner;
end;

procedure TThemeShift.Assign(Source: TPersistent);
begin
  if Source is TThemeShift then begin
    FHue := TThemeShift(Source).FHue;
    FSaturation := TThemeShift(Source).FSaturation;
    FLightness := TThemeShift(Source).FLightness;
    FOwner.Apply;
  end else inherited Assign(Source);
end;

procedure TThemeShift.setValue(index: integer; value: integer);
begin
  match index of
    0: begin
      if FHue = value then exit;
      FHue := value;
    end;
    1: begin
      if FSaturation = value then exit;
      FSaturation := value;
    end;
    _: begin
      if FLightness = value then exit;
      FLightness := value;
    end;
  end;
  FOwner.Apply;
end;

{ TThemeScrolling }

constructor TThemeScrolling.Create(owner: TAppTheme);
begin
  inherited Create;
  FOwner := owner;
  FSpeed := 100;
  FSmooth := true;
  FGlideTime := 150;
end;

procedure TThemeScrolling.Assign(Source: TPersistent);
begin
  if Source is TThemeScrolling then begin
    FSpeed := TThemeScrolling(Source).FSpeed;
    FSmooth := TThemeScrolling(Source).FSmooth;
    FGlideTime := TThemeScrolling(Source).FGlideTime;
    FOwner.applyScrolling;
  end else inherited Assign(Source);
end;

procedure TThemeScrolling.setSpeed(value: integer);
begin
  if value < 1 then value := 1;
  if FSpeed = value then exit;
  FSpeed := value;
  FOwner.applyScrolling;
end;

procedure TThemeScrolling.setSmooth(value: boolean);
begin
  if FSmooth = value then exit;
  FSmooth := value;
  FOwner.applyScrolling;
end;

procedure TThemeScrolling.setGlideTime(value: integer);
begin
  if value < 0 then value := 0;
  if FGlideTime = value then exit;
  FGlideTime := value;
  FOwner.applyScrolling;
end;

{ TThemeRendering }

constructor TThemeRendering.Create(owner: TAppTheme);
begin
  inherited Create;
  FOwner := owner;
  FShapes := aaHigh;
  FTextQuality := fqDefault;
end;

procedure TThemeRendering.Assign(Source: TPersistent);
begin
  if Source is TThemeRendering then begin
    FShapes := TThemeRendering(Source).FShapes;
    FTextQuality := TThemeRendering(Source).FTextQuality;
    FEverywhere := TThemeRendering(Source).FEverywhere;
    FOwner.applyRendering;
  end else inherited Assign(Source);
end;

procedure TThemeRendering.setShapes(value: TShapeAntialiasing);
begin
  if FShapes = value then exit;
  FShapes := value;
  FOwner.applyRendering;
end;

procedure TThemeRendering.setTextQuality(value: TFontQuality);
begin
  if FTextQuality = value then exit;
  FTextQuality := value;
  FOwner.applyRendering;
end;

procedure TThemeRendering.setEverywhere(value: boolean);
begin
  if FEverywhere = value then exit;
  FEverywhere := value;
  FOwner.applyRendering;
end;

{ TAppTheme }

// the engine calls a plain procedure
procedure instanceSystemChanged;
begin
  if theInstance <> nil then theInstance.systemChanged;
end;

constructor TAppTheme.Create(AOwner: TComponent);
begin
  // the designer refuses a second theme on a form
  if (AOwner <> nil) and (csDesigning in AOwner.ComponentState) and not (csLoading in AOwner.ComponentState) then
    for var i := 0 to AOwner.ComponentCount-1 do
      if AOwner.Components[i] is TAppTheme then raise EComponentError.CreateFmt(ERROR_SECOND_THEME, [AOwner.Components[i].Name]);
  inherited Create(AOwner);
  // designed forms may each carry one; the live application gets one only,
  // checked when it applies
  if theInstance = nil then theInstance := self;
  FActive := true;
  FPreset := tpSystem;
  FCustom := TThemeColors.Create(self);
  FThemes := TNamedThemes.Create(self);
  FIconFit := TIconFitting.Create(self);
  FEffects := TThemeEffectSettings.Create(self);
  FShift := TThemeShift.Create(self);
  FScrolling := TThemeScrolling.Create(self);
  FRendering := TThemeRendering.Create(self);
end;

destructor TAppTheme.Destroy;
begin
  // the look stays on screen: the component usually dies with the main form
  if (theInstance = self) and not (csDesigning in ComponentState) then onSystemThemeChange := nil;
  if theInstance = self then theInstance := nil;
  FCustom.Free;
  FThemes.Free;
  FIconFit.Free;
  FEffects.Free;
  FShift.Free;
  FScrolling.Free;
  FRendering.Free;
  FreeAndNil(FListeners);
  if not (csDesigning in ComponentState) then Screen.RemoveHandlerNewFormCreated(@formCreated);
  inherited Destroy;
end;

class function TAppTheme.Instance: TAppTheme;
begin
  result := theInstance;
end;

// the list comes to life on the first handler, which may be added while the
// theme is still in its constructor
procedure TAppTheme.AddHandlerChange(handler: TNotifyEvent);
begin
  if FListeners = nil then FListeners := TMethodList.Create;
  FListeners.Add(TMethod(handler));
end;

procedure TAppTheme.RemoveHandlerChange(handler: TNotifyEvent);
begin
  if FListeners <> nil then FListeners.Remove(TMethod(handler));
end;

class function TAppTheme.Supported: boolean;
begin
  result := themeSupported;
end;

procedure TAppTheme.Loaded;
begin
  inherited Loaded;
  Apply;
end;

function TAppTheme.resolved: TThemePreset;
begin
  result := FPreset;
  if result = tpSystem then result := if systemDark then tpDark else tpLight;
end;

function TAppTheme.Palette: TPalette;
begin
  if not FActive or (FPreset = tpNone) then exit(systemPalette);
  var named := if FPreset = tpCustom then currentTheme else nil;
  if named <> nil then result := named.Palette
  else if FPreset = tpCustom then result := buildPalette(FCustom.FSeed)
  else result := presetPalette(resolved);
  result := adjustPalette(result, FShift.FHue, FShift.FSaturation, FShift.FLightness);
  // the fill under the mouse: the surface this far on the way to the text
  result[COLOR_HOVER] := mix(result[COLOR_BTNFACE], result[COLOR_BTNTEXT], FEffects.FHoverStrength);
end;

function TAppTheme.IsDark: boolean;
begin
  result := isDarkColor(Palette[COLOR_BTNFACE]);
end;

procedure TAppTheme.Apply;
begin
  if csLoading in ComponentState then exit;
  if csDesigning in ComponentState then begin
    if FListeners <> nil then FListeners.CallNotifyEvents(self);
    exit;
  end;
  if theInstance <> self then raise EComponentError.Create('Only one TAppTheme per application');
  applyScrolling;
  applyRendering;
  // nothing answers the mouse at a strength of zero
  var effects := FEffects.FEffects;
  effects.Hover := FEffects.FHoverStrength > 0;
  setThemeEffects(effects);
  useHoverStrength(FEffects.FHoverStrength);
  if FActive and (FPreset <> tpNone) then applyTheme(Palette) else dropTheme;
  useIconFit(FIconFit.FFit);
  themeIcons(clBtnFace);
  // the desktop switch between light and dark is followed only by the live
  // application; the IDE keeps its own handler
  onSystemThemeChange := @instanceSystemChanged;
  if FListeners <> nil then FListeners.CallNotifyEvents(self);
  if Assigned(FOnChange) then FOnChange(self);
end;

procedure TAppTheme.systemChanged;
begin
  if FActive and (FPreset = tpSystem) then Apply;
end;

procedure TAppTheme.setActive(value: boolean);
begin
  if FActive = value then exit;
  FActive := value;
  Apply;
end;

// the wheel settings go to the LCL; a live application only, the IDE keeps its own
procedure TAppTheme.applyScrolling;
begin
  if csDesigning in ComponentState then exit;
  if csLoading in ComponentState then exit;
  WheelScrolling.Speed := FScrolling.FSpeed;
  WheelScrolling.Smooth := FScrolling.FSmooth;
  WheelScrolling.GlideTime := FScrolling.FGlideTime;
end;

// the rendering goes to the controls of this package; a live application only
procedure TAppTheme.applyRendering;
begin
  if csDesigning in ComponentState then exit;
  if csLoading in ComponentState then exit;
  shapeAntialiasing := FRendering.FShapes;
  textQuality := FRendering.FTextQuality;
  // the quality on the font of a form reaches every control with ParentFont
  if FRendering.FEverywhere then begin
    for var i := 0 to Screen.CustomFormCount-1 do Screen.CustomForms[i].Font.Quality := FRendering.FTextQuality;
    Screen.AddHandlerNewFormCreated(@formCreated);
  end else Screen.RemoveHandlerNewFormCreated(@formCreated);
  for var i := 0 to Screen.CustomFormCount-1 do Screen.CustomForms[i].Invalidate;
end;

procedure TAppTheme.formCreated(Sender: TObject; Form: TCustomForm);
begin
  if FRendering.FEverywhere then Form.Font.Quality := FRendering.FTextQuality;
end;

procedure TAppTheme.setRendering(value: TThemeRendering);
begin
  FRendering.Assign(value);
end;

procedure TAppTheme.setEffects(value: TThemeEffectSettings);
begin
  FEffects.Assign(value);
end;

procedure TAppTheme.setShift(value: TThemeShift);
begin
  FShift.Assign(value);
end;

procedure TAppTheme.setScrolling(value: TThemeScrolling);
begin
  FScrolling.Assign(value);
end;

procedure TAppTheme.setPreset(value: TThemePreset);
begin
  if FPreset = value then exit;
  FPreset := value;
  Apply;
end;

procedure TAppTheme.setCustom(value: TThemeColors);
begin
  FCustom.Assign(value);
end;

procedure TAppTheme.setThemes(value: TNamedThemes);
begin
  FThemes.Assign(value);
end;

procedure TAppTheme.setTheme(const value: string);
begin
  if (FTheme = value) and ((value = '') or (FPreset = tpCustom)) then exit;
  FTheme := value;
  if (value <> '') and not (csLoading in ComponentState) then FPreset := tpCustom;
  Apply;
end;

function TAppTheme.currentTheme: TNamedTheme;
begin
  result := if FTheme <> '' then FThemes.find(FTheme) else nil;
  if (result = nil) and (FThemes.Count > 0) then result := FThemes[0];
end;

procedure TAppTheme.themesChanged;
begin
  if csLoading in ComponentState then exit;
  if FPreset = tpCustom then Apply
  else if FListeners <> nil then FListeners.CallNotifyEvents(self);
end;

procedure TAppTheme.setIconFit(value: TIconFitting);
begin
  FIconFit.Assign(value);
end;

function TAppTheme.customStored: boolean;
begin
  result := FHasCustom or (FPreset = tpCustom);
end;

procedure TAppTheme.customChanging;
begin
  if csLoading in ComponentState then exit;
  var named := currentTheme;
  if FPreset <> tpCustom then FCustom.FSeed := seedOf(presetPalette(resolved))
  else if named <> nil then FCustom.FSeed := named.Seed;
end;

procedure TAppTheme.customChanged;
begin
  FHasCustom := true;
  // the seed streams in after the preset, which stays what the form says
  if not (csLoading in ComponentState) then FPreset := tpCustom;
  Apply;
end;

procedure TAppTheme.iconFitChanged;
begin
  Apply;
end;

end.
