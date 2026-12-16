{ SPDX-FileCopyrightText: 2026 Unleashed Pascal Team <https://unleashedpascal.org>
  SPDX-License-Identifier: MPL-2.0

  This Source Code Form is subject to the terms of the Mozilla Public License,
  v. 2.0. If a copy of the MPL was not distributed with this file, You can
  obtain one at https://mozilla.org/MPL/2.0/.

  These notices must be kept in copies and modified versions (MPL-2.0 sec. 3.1);
  add yours below. }

unit MiniMapManager;

{$mode unleashed}

interface

uses
  Classes, SysUtils, Forms, SrcEditorIntf, MiniMapConfig, MiniMapView;

type

  { keeps one map per open source editor, driven by the editor lifecycle
    events of the source editor manager }

  TMiniMapManager = class(TComponent)
  private
    fViews: TFPList;
    fSettings: TMapSettings;
    fHooked: boolean;
    // editor windows with a state of their own; the others follow the setting
    fShownWindows: TFPList;
    fHiddenWindows: TFPList;
    fOnApplied: TNotifyEvent;
    function viewCount: integer;
    function viewAt(index: integer): TMiniMapView;
    function viewFor(aEditor: TSourceEditorInterface): TMiniMapView;
    procedure configView(view: TMiniMapView);
    procedure hookEvents(enable: boolean);
    procedure dropView(view: TMiniMapView);
    procedure syncEditor(aEditor: TSourceEditorInterface);
    procedure syncOpenEditors;
    procedure editorCreated(Sender: TObject);
    procedure editorReconfigured(Sender: TObject);
    procedure editorDestroyed(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(aOwner: TComponent); override;
    destructor Destroy; override;
    procedure loadConfig;
    procedure saveConfig;
    procedure applySettings(const src: TMapSettings);
    procedure toggleShown;
    // the maps of one editor window; a window never set follows the setting
    function windowShown(window: TSourceEditorWindowInterface): boolean;
    procedure setWindowShown(window: TSourceEditorWindowInterface; shown: boolean);
    property settings: TMapSettings read fSettings;
    // after every applySettings, from the menu or the options page alike
    property onApplied: TNotifyEvent read fOnApplied write fOnApplied;
  end;

var
  mapManager: TMiniMapManager = nil;

implementation

constructor TMiniMapManager.Create(aOwner: TComponent);
begin
  inherited Create(aOwner);
  fViews := TFPList.Create;
  fShownWindows := TFPList.Create;
  fHiddenWindows := TFPList.Create;
  fSettings := defaultMapSettings;
end;

destructor TMiniMapManager.Destroy;
begin
  hookEvents(False);
  fViews.Free;
  fShownWindows.Free;
  fHiddenWindows.Free;
  inherited Destroy;
end;

function TMiniMapManager.windowShown(window: TSourceEditorWindowInterface): boolean;
begin
  if fHiddenWindows.IndexOf(window) >= 0 then exit(false);
  result := fSettings.shown or (fShownWindows.IndexOf(window) >= 0);
end;

procedure TMiniMapManager.setWindowShown(window: TSourceEditorWindowInterface; shown: boolean);
begin
  if window = nil then exit;
  fShownWindows.Remove(window);
  fHiddenWindows.Remove(window);
  if shown then fShownWindows.Add(window) else fHiddenWindows.Add(window);
  window.FreeNotification(self);
  for var i := 0 to window.Count-1 do syncEditor(window.Items[i]);
end;

function TMiniMapManager.viewCount: integer;
begin
  result := fViews.Count;
end;

function TMiniMapManager.viewAt(index: integer): TMiniMapView;
begin
  result := TMiniMapView(fViews[index]);
end;

function TMiniMapManager.viewFor(aEditor: TSourceEditorInterface): TMiniMapView;
begin
  result := nil;
  for var i := 0 to viewCount-1 do
    if viewAt(i).editor = aEditor then exit(viewAt(i));
end;

procedure TMiniMapManager.configView(view: TMiniMapView);
begin
  view.Width := fSettings.mapWidth;
  view.bandColor := fSettings.bandColor;
  view.bandTint := fSettings.bandTint;
  view.followTheme := fSettings.followTheme;
  view.fontSize := fSettings.fontSize;
  view.updateLayout;
end;

procedure TMiniMapManager.hookEvents(enable: boolean);
begin
  if (fHooked = enable) or (SourceEditorManagerIntf = nil) then exit;
  fHooked := enable;
  if enable then begin
    SourceEditorManagerIntf.RegisterChangeEvent(semEditorCreate, @editorCreated);
    SourceEditorManagerIntf.RegisterChangeEvent(semEditorMoved, @editorCreated);
    SourceEditorManagerIntf.RegisterChangeEvent(semEditorCloned, @editorCreated);
    SourceEditorManagerIntf.RegisterChangeEvent(semEditorReConfigured, @editorReconfigured);
    SourceEditorManagerIntf.RegisterChangeEvent(semEditorDestroy, @editorDestroyed);
  end else begin
    SourceEditorManagerIntf.UnRegisterChangeEvent(semEditorCreate, @editorCreated);
    SourceEditorManagerIntf.UnRegisterChangeEvent(semEditorMoved, @editorCreated);
    SourceEditorManagerIntf.UnRegisterChangeEvent(semEditorCloned, @editorCreated);
    SourceEditorManagerIntf.UnRegisterChangeEvent(semEditorReConfigured, @editorReconfigured);
    SourceEditorManagerIntf.UnRegisterChangeEvent(semEditorDestroy, @editorDestroyed);
  end;
end;

procedure TMiniMapManager.dropView(view: TMiniMapView);
begin
  fViews.Remove(view);
  view.unhook;
  view.Hide;
  Application.ReleaseComponent(view);
end;

// gives the editor its map or takes it away, as its window says
procedure TMiniMapManager.syncEditor(aEditor: TSourceEditorInterface);
begin
  var win := SourceEditorManagerIntf.SourceWindowWithEditor(aEditor);
  var wanted := (win <> nil) and windowShown(win);
  var view := viewFor(aEditor);
  // a map that moved with its editor still belongs to the window it left
  if (view <> nil) and (not wanted or (view.Owner <> win)) then begin
    dropView(view);
    view := nil;
  end;
  if (view <> nil) or not wanted then exit;
  view := TMiniMapView.Create(win);
  fViews.Add(view);
  view.FreeNotification(self);
  configView(view);
  view.editor := aEditor; // parents the map inside the editor
end;

procedure TMiniMapManager.syncOpenEditors;
begin
  if SourceEditorManagerIntf = nil then exit;
  for var i := 0 to SourceEditorManagerIntf.SourceEditorCount-1 do
    syncEditor(SourceEditorManagerIntf.SourceEditors[i]);
end;

procedure TMiniMapManager.editorCreated(Sender: TObject);
begin
  syncEditor(TSourceEditorInterface(Sender));
end;

procedure TMiniMapManager.editorReconfigured(Sender: TObject);
begin
  var view := viewFor(TSourceEditorInterface(Sender));
  if view <> nil then view.reconfigure;
end;

procedure TMiniMapManager.editorDestroyed(Sender: TObject);
begin
  var view := viewFor(TSourceEditorInterface(Sender));
  if view <> nil then dropView(view);
end;

procedure TMiniMapManager.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then exit;
  if AComponent is TMiniMapView then fViews.Remove(AComponent);
  fShownWindows.Remove(AComponent);
  fHiddenWindows.Remove(AComponent);
end;

procedure TMiniMapManager.loadConfig;
begin
  applySettings(loadMapSettings);
end;

procedure TMiniMapManager.saveConfig;
begin
  saveMapSettings(fSettings);
end;

procedure TMiniMapManager.applySettings(const src: TMapSettings);
begin
  fSettings := clampMapSettings(src);
  // the events stay hooked while no map shows: a window with a state of its
  // own may show one, and a closing editor has to let go of its map
  hookEvents(True);
  syncOpenEditors;
  for var i := 0 to viewCount-1 do begin
    configView(viewAt(i));
    viewAt(i).reconfigure;
  end;
  if Assigned(fOnApplied) then fOnApplied(self);
end;

procedure TMiniMapManager.toggleShown;
begin
  var next := fSettings;
  next.shown := not next.shown;
  applySettings(next);
  saveConfig;
end;

end.
