unit ProjectDescriptorTypes;

{$mode objfpc}{$H+}
{$multilinestringlineending PLATFORM}

interface

uses
  Classes, SysUtils,
  // LCL
  Controls, Forms,
  // Codetools
  FileProcs,
  // LazUtils
  LazFileUtils, LazUTF8,
  // IdeIntf
  CompOptsIntf, ProjectIntf, LazIDEIntf,
  // IDE
  frmCustomApplicationOptions, LazarusIDEStrConsts, Project, W32Manifest,
  EnvironmentOpts, SourceEditor;

type

  //----------------------------------------------------------------------------

  { TProjectApplicationDescriptor }

  TProjectApplicationDescriptor = class(TProjectDescriptor)
  public
    constructor Create; override;
    function GetLocalizedName: string; override;
    function GetLocalizedDescription: string; override;
    function InitProject(AProject: TLazProject): TModalResult; override;
    function CreateStartFiles({%H-}AProject: TLazProject): TModalResult; override;
  end;

  { TProjectSimpleProgramDescriptor }

  TProjectSimpleProgramDescriptor = class(TProjectDescriptor)
  private
    // caret position of the {caret} marker in the generated source
    FCaretX, FCaretY: integer;
  public
    constructor Create; override;
    function GetLocalizedName: string; override;
    function GetLocalizedDescription: string; override;
    function InitProject(AProject: TLazProject): TModalResult; override;
    function CreateStartFiles(AProject: TLazProject): TModalResult; override;
  end;

  { TProjectProgramDescriptor }

  TProjectProgramDescriptor = class(TProjectDescriptor)
  public
    constructor Create; override;
    function GetLocalizedName: string; override;
    function GetLocalizedDescription: string; override;
    function InitProject(AProject: TLazProject): TModalResult; override;
    function CreateStartFiles(AProject: TLazProject): TModalResult; override;
  end;

  { TProjectConsoleApplicationDescriptor }

  TProjectConsoleApplicationDescriptor = class(TProjectDescriptor)
  protected
    FCaretPos: TPoint;
  public
    constructor Create; override;
    function GetLocalizedName: string; override;
    function GetLocalizedDescription: string; override;
    function InitProject(AProject: TLazProject): TModalResult; override;
    function CreateStartFiles(AProject: TLazProject): TModalResult; override;
  end;

  { TProjectLibraryDescriptor }

  TProjectLibraryDescriptor = class(TProjectDescriptor)
  public
    constructor Create; override;
    function GetLocalizedName: string; override;
    function GetLocalizedDescription: string; override;
    function InitProject(AProject: TLazProject): TModalResult; override;
    function CreateStartFiles(AProject: TLazProject): TModalResult; override;
  end;

  { TProjectManualProgramDescriptor }

  TProjectManualProgramDescriptor = class(TProjectDescriptor)
  private
    FAddMainSource: boolean;
  public
    constructor Create; override;
    function GetLocalizedName: string; override;
    function GetLocalizedDescription: string; override;
    function InitProject(AProject: TLazProject): TModalResult; override;
    function CreateStartFiles(AProject: TLazProject): TModalResult; override;
  public
    property AddMainSource: boolean read FAddMainSource write FAddMainSource;
  end;

  { TProjectEmptyProgramDescriptor }

  TProjectEmptyProgramDescriptor = class(TProjectManualProgramDescriptor)
  public
    constructor Create; override;
  end;

  { TProjectStaticLibraryDescriptor }

  TProjectStaticLibraryDescriptor = class(TProjectDescriptor)
  private
    FCaretX, FCaretY: integer;
  public
    constructor Create; override;
    function GetLocalizedName: string; override;
    function GetLocalizedDescription: string; override;
    function InitProject(AProject: TLazProject): TModalResult; override;
    function CreateStartFiles(AProject: TLazProject): TModalResult; override;
  end;

  { TProjectMinimalExecutableDescriptor }

  TProjectMinimalExecutableDescriptor = class(TProjectDescriptor)
  private
    FCaretX, FCaretY: integer;
  public
    constructor Create; override;
    function GetLocalizedName: string; override;
    function GetLocalizedDescription: string; override;
    function InitProject(AProject: TLazProject): TModalResult; override;
    function CreateStartFiles(AProject: TLazProject): TModalResult; override;
  end;

  { TProjectWinAPIApplicationDescriptor }

  TProjectWinAPIApplicationDescriptor = class(TProjectDescriptor)
  private
    FCaretX, FCaretY: integer;
  public
    constructor Create; override;
    function GetLocalizedName: string; override;
    function GetLocalizedDescription: string; override;
    function InitProject(AProject: TLazProject): TModalResult; override;
    function CreateStartFiles(AProject: TLazProject): TModalResult; override;
  end;


implementation

procedure SetCaretPosInActiveEditor(aPos: TPoint);
begin
  if assigned(SourceEditorManager.ActiveEditor) then
    with SourceEditorManager.ActiveEditor.EditorComponent do
    begin
      MoveCaretIgnoreEOL(aPos);
      TopLine:=aPos.Y-LinesInWindow div 2;
    end;
end;

{ TProjectApplicationDescriptor }

constructor TProjectApplicationDescriptor.Create;
begin
  inherited Create;
  Name:=ProjDescNameApplication;
  Flags:=Flags+[pfUseDefaultCompilerOptions];
end;

function TProjectApplicationDescriptor.GetLocalizedName: string;
begin
  Result:=dlgPOApplication;
end;

function TProjectApplicationDescriptor.GetLocalizedDescription: string;
begin
  Result:=lisApplicationProgramDescriptor;
end;

function TProjectApplicationDescriptor.InitProject(AProject: TLazProject): TModalResult;
var
  NewSource: String;
  MainFile: TLazProjectFile;
begin
  Result:=inherited InitProject(AProject);

  MainFile:=AProject.CreateProjectFile('project1.lpr');
  MainFile.IsPartOfProject:=true;
  AProject.AddFile(MainFile,false);
  AProject.MainFileID:=0;
  AProject.UseAppBundle:=true;
  AProject.UseManifest:=true;
  AProject.Scaled:=true;
  (AProject as TProject).ProjResources.XPManifest.DpiAware := xmdaTrue;
  AProject.LoadDefaultIcon;

  // create program source
  NewSource:='''
  program Project1;

  {$mode unleashed}

  uses
    {$IFDEF UNIX}
    cthreads,
    {$ENDIF}
    {$IFDEF HASAMIGA}
    athreads,
    {$ENDIF}
    Interfaces, // this includes the LCL widgetset
    Forms
    { you can add units after this };

  begin
    RequireDerivedFormResource:=True;
    Application.Scaled:=True;
    {$PUSH}{$WARN 5044 OFF}
    Application.MainFormOnTaskbar:=True;
    {$POP}
    Application.Initialize;
    Application.Run;
  end.
  '''+LineEnding+LineEnding;
  AProject.MainFile.SetSourceText(NewSource,true);

  // add lcl pp/pas dirs to source search path
  AProject.AddPackageDependency('LCL');
  AProject.LazCompilerOptions.Win32GraphicApp:=true;
  AProject.LazCompilerOptions.UnitOutputDirectory:='lib'+PathDelim+'$(TargetCPU)-$(TargetOS)';
  AProject.LazCompilerOptions.TargetFilename:='project1';
end;

function TProjectApplicationDescriptor.CreateStartFiles(AProject: TLazProject
  ): TModalResult;
begin
  Result:=LazarusIDE.DoNewEditorFile(FileDescriptorForm,'','',
                         [nfIsPartOfProject,nfOpenInEditor,nfCreateDefaultSrc]);
end;

{ TProjectSimpleProgramDescriptor }

constructor TProjectSimpleProgramDescriptor.Create;
begin
  inherited Create;
  Name:=ProjDescNameSimpleProgram;
  Flags:=Flags-[pfMainUnitHasCreateFormStatements,pfMainUnitHasTitleStatement,pfMainUnitHasScaledStatement]
              +[pfUseDefaultCompilerOptions];
end;

function TProjectSimpleProgramDescriptor.GetLocalizedName: string;
begin
  Result:=lisSimpleProgram;
end;

function TProjectSimpleProgramDescriptor.GetLocalizedDescription: string;
begin
  Result:=lisSimpleProgramProgramDescriptor;
end;

// line/column (1-based) of the {caret} marker, (1,1) if it is absent
procedure FindCaretMarker(const Src: string; out X, Y: integer);
var
  sl: TStringList;
  i, p: integer;
begin
  X:=1;
  Y:=1;
  sl:=TStringList.Create;
  try
    sl.Text:=Src;
    for i:=0 to sl.Count-1 do
    begin
      p:=Pos('{caret}', sl[i]);
      if p>0 then
      begin
        X:=p;
        Y:=i+1;
        break;
      end;
    end;
  finally
    sl.Free;
  end;
end;

function TProjectSimpleProgramDescriptor.InitProject(AProject: TLazProject): TModalResult;
var
  NewSource: String;
  MainFile: TLazProjectFile;
  AppName, MainProc, ModeRepl: string;
begin
  Result:=inherited InitProject(AProject);

  MainFile:=AProject.CreateProjectFile('project1.lpr');
  MainFile.IsPartOfProject:=true;
  AProject.AddFile(MainFile,false);
  AProject.MainFileID:=0;

  AppName:=EnvironmentOptions.SimpleProgramAppName;
  MainProc:=EnvironmentOptions.SimpleProgramMainProc;
  // {mode} carries its own trailing blank line, so omitting it leaves no orphan line
  if EnvironmentOptions.SimpleProgramModeUnleashed then
    ModeRepl:='{$mode unleashed}'+LineEnding+LineEnding
  else
    ModeRepl:='';

  // create program source
  NewSource:='''
  program {programname};

  {mode}procedure {mainproc};
  begin
    {caret}
  end;

  begin
    {mainproc};
  end.
  '''+LineEnding+LineEnding;
  NewSource:=StringReplace(NewSource,'{programname}',AppName,[]);
  NewSource:=StringReplace(NewSource,'{mode}',ModeRepl,[]);
  NewSource:=StringReplace(NewSource,'{mainproc}',MainProc,[rfReplaceAll]);

  FindCaretMarker(NewSource,FCaretX,FCaretY);
  NewSource:=StringReplace(NewSource,'{caret}','',[]);

  AProject.MainFile.SetSourceText(NewSource,true);

  AProject.LazCompilerOptions.UnitOutputDirectory:='lib'+PathDelim+'$(TargetCPU)-$(TargetOS)';
  AProject.LazCompilerOptions.TargetFilename:='project1';
end;

function TProjectSimpleProgramDescriptor.CreateStartFiles(AProject: TLazProject): TModalResult;
begin
  Result:=LazarusIDE.DoOpenEditorFile(AProject.MainFile.Filename,-1,-1,
                                      [ofProjectLoading,ofRegularFile]);
  SetCaretPosInActiveEditor(Point(FCaretX,FCaretY));
end;

{ TProjectProgramDescriptor }

constructor TProjectProgramDescriptor.Create;
begin
  inherited Create;
  Name:=ProjDescNameProgram;
  Flags:=Flags-[pfMainUnitHasCreateFormStatements,pfMainUnitHasTitleStatement,pfMainUnitHasScaledStatement]
              +[pfUseDefaultCompilerOptions];
end;

function TProjectProgramDescriptor.GetLocalizedName: string;
begin
  Result:=lisProgram;
end;

function TProjectProgramDescriptor.GetLocalizedDescription: string;
begin
  Result:=lisProgramProgramDescriptor;
end;

function TProjectProgramDescriptor.InitProject(AProject: TLazProject): TModalResult;
var
  NewSource: String;
  MainFile: TLazProjectFile;
begin
  Result:=inherited InitProject(AProject);

  MainFile:=AProject.CreateProjectFile('project1.lpr');
  MainFile.IsPartOfProject:=true;
  AProject.AddFile(MainFile,false);
  AProject.MainFileID:=0;

  // create program source
  NewSource:='''
  program Project1;

  {$mode unleashed}

  uses
    {$IFDEF UNIX}
    cthreads,
    {$ENDIF}
    Classes
    { you can add units after this };

  begin

  end.
  '''+LineEnding+LineEnding;
  AProject.MainFile.SetSourceText(NewSource,true);

  AProject.LazCompilerOptions.UnitOutputDirectory:='lib'+PathDelim+'$(TargetCPU)-$(TargetOS)';
  AProject.LazCompilerOptions.TargetFilename:='project1';
end;

function TProjectProgramDescriptor.CreateStartFiles(AProject: TLazProject): TModalResult;
begin
  Result:=LazarusIDE.DoOpenEditorFile(AProject.MainFile.Filename,-1,-1,
                                      [ofProjectLoading,ofRegularFile]);
  SetCaretPosInActiveEditor(Point(3,13));
end;

{ TProjectManualProgramDescriptor }

constructor TProjectManualProgramDescriptor.Create;
begin
  inherited Create;
  VisibleInNewDialog:=false;
  Name:=ProjDescNameCustomProgram;
  Flags:=Flags-[pfMainUnitHasUsesSectionForAllUnits,
                pfMainUnitHasCreateFormStatements,
                pfMainUnitHasTitleStatement,
                pfMainUnitHasScaledStatement]
              +[pfUseDefaultCompilerOptions];
  FAddMainSource:=true;
end;

function TProjectManualProgramDescriptor.GetLocalizedName: string;
begin
  Result:=lisCustomProgram;
end;

function TProjectManualProgramDescriptor.GetLocalizedDescription: string;
begin
  Result:=lisCustomProgramProgramDescriptor;
end;

function TProjectManualProgramDescriptor.InitProject(AProject: TLazProject): TModalResult;
var
  NewSource: String;
  MainFile: TLazProjectFile;
begin
  Result:=inherited InitProject(AProject);

  if AddMainSource then begin
    MainFile:=AProject.CreateProjectFile('project1.pas');
    MainFile.IsPartOfProject:=true;
    AProject.AddFile(MainFile,false);
    AProject.MainFileID:=0;

    // create program source
    NewSource:='''
    program Project1;

    {$mode unleashed}

    uses
      Classes, SysUtils
      { you can add units after this };

    begin

    end.
    '''+LineEnding+LineEnding;
    AProject.MainFile.SetSourceText(NewSource,true);
    AProject.LazCompilerOptions.Win32GraphicApp:=false;
  end;
end;

function TProjectManualProgramDescriptor.CreateStartFiles(AProject: TLazProject
  ): TModalResult;
begin
  if AProject.MainFile<>nil then
  begin
    Result:=LazarusIDE.DoOpenEditorFile(AProject.MainFile.Filename,-1,-1,
                                        [ofProjectLoading,ofRegularFile]);
    SetCaretPosInActiveEditor(Point(3,10));
  end
  else
    Result:=mrCancel;
end;

{ TProjectEmptyProgramDescriptor }

constructor TProjectEmptyProgramDescriptor.Create;
begin
  inherited Create;
  FAddMainSource:=false;
end;

{ TProjectConsoleApplicationDescriptor }

constructor TProjectConsoleApplicationDescriptor.Create;
begin
  inherited Create;
  Name:=ProjDescNameConsoleApplication;
  Flags:=Flags-[pfMainUnitHasCreateFormStatements,pfMainUnitHasTitleStatement,pfMainUnitHasScaledStatement]
              +[pfUseDefaultCompilerOptions];
  FCaretPos := Point(1,1);
end;

function TProjectConsoleApplicationDescriptor.GetLocalizedName: string;
begin
  Result:=lisConsoleApplication;
end;

function TProjectConsoleApplicationDescriptor.GetLocalizedDescription: string;
begin
  Result:=lisConsoleApplicationProgramDescriptor;
end;

function TProjectConsoleApplicationDescriptor.InitProject(AProject: TLazProject
  ): TModalResult;
var
  NewSource: String;
  MainFile: TLazProjectFile;
  C, T : String;
  CC,CD,CU,CS, CO : Boolean;
  CaretX, CaretY: integer;

begin
  Result:=inherited InitProject(AProject);
  If Result<>mrOk then
    Exit;
  With TCustomApplicationOptionsForm.Create(Application) do
    try
      Result:=ShowModal;
      If Result<>mrOk then
        Exit;
      C:=Trim(AppClassName);
      T:=StringReplace(Title,'''','''''',[rfReplaceAll]);
      CC:=CodeConstructor;
      CD:=CodeDestructor;
      CU:=CodeUsage;
      CS:=CodeStopOnError;
      CO:=CodeCheckOptions;
    finally
      Free;
    end;
  MainFile:=AProject.CreateProjectFile('project1.lpr');
  MainFile.IsPartOfProject:=true;
  AProject.AddFile(MainFile,false);
  AProject.MainFileID:=0;

  AProject.LazCompilerOptions.UnitOutputDirectory:='lib'+PathDelim+'$(TargetCPU)-$(TargetOS)';
  AProject.LazCompilerOptions.TargetFilename:='project1';
  AProject.LazCompilerOptions.Win32GraphicApp:=false;

  // create program source
  NewSource:='''
  program Project1;

  {$mode unleashed}

  uses
    {$IFDEF UNIX}
    cthreads,
    {$ENDIF}
    Classes, SysUtils, CustApp
    { you can add units after this };

  type

    { {classname} }

    {classname} = class(TCustomApplication)
    protected
      procedure DoRun; override;
    public
  '''+LineEnding;
  If CC or CS then
    NewSource:=NewSource+'    constructor Create(TheOwner: TComponent); override;'+LineEnding;
  if CD then
    NewSource:=NewSource+'    destructor Destroy; override;'+LineEnding;
  if CU then
    NewSource:=NewSource+'    procedure WriteHelp; virtual;'+LineEnding;
  NewSource:=NewSource+'''
    end;

  { {classname} }

  procedure {classname}.DoRun;
  var
    ErrorMsg: String;
  begin
  '''+LineEnding;
  if CO then
    NewSource:=NewSource+'''
      // quick check parameters
      ErrorMsg:=CheckOptions('h','help');
      if ErrorMsg<>'' then begin
        ShowException(Exception.Create(ErrorMsg));
        Terminate;
        Exit;
      end;
    '''+LineEnding+LineEnding;
  If CU then
    NewSource:=NewSource+'''
      // parse parameters
      if HasOption('h','help') then begin
        WriteHelp;
        Terminate;
        Exit;
      end;
    '''+LineEnding+LineEnding;
  NewSource:=NewSource+'''
  {caret}

    // stop program loop
    Terminate;
  end;
  '''+LineEnding+LineEnding;
  If CC or CS then
    begin
    NewSource:=NewSource+'''
    constructor {classname}.Create(TheOwner: TComponent);
    begin
      inherited Create(TheOwner);
    '''+LineEnding;
    If CS then
    NewSource:=NewSource+'  StopOnException:=True;'+LineEnding;
    NewSource:=NewSource+'end;'+LineEnding+LineEnding;
    end;
  If CD then
    NewSource:=NewSource+'''
    destructor {classname}.Destroy;
    begin
      inherited Destroy;
    end;
    '''+LineEnding+LineEnding;
  If CU then
    NewSource:=NewSource+'''
    procedure {classname}.WriteHelp;
    begin
      { add your help code here }
      writeln('Usage: ',ExeName,' -h');
    end;
    '''+LineEnding+LineEnding;
  NewSource:=NewSource+'''
  var
    Application: {classname};
  begin
    Application:={classname}.Create(nil);
  '''+LineEnding;
  If (T<>'') then
    begin
    AProject.Flags:=AProject.Flags+[pfMainUnitHasTitleStatement];
    AProject.Title:=T;
    NewSource:=NewSource+'  Application.Title:=''{title}'';'+LineEnding;
    end;
  NewSource:=NewSource+'''
    Application.Run;
    Application.Free;
  end.
  '''+LineEnding+LineEnding;
  NewSource:=StringReplace(NewSource,'{classname}',C,[rfReplaceAll]);
  FindCaretMarker(NewSource,CaretX,CaretY);
  FCaretPos := Point(3,CaretY); // remember position for move the caret
  NewSource:=StringReplace(NewSource,'{caret}','',[]);
  NewSource:=StringReplace(NewSource,'{title}',T,[]);
  AProject.MainFile.SetSourceText(NewSource,true);
end;

function TProjectConsoleApplicationDescriptor.CreateStartFiles(
  AProject: TLazProject): TModalResult;
begin
  Result:=LazarusIDE.DoOpenEditorFile(AProject.MainFile.Filename,-1,-1,
                                      [ofProjectLoading,ofRegularFile]);
  SetCaretPosInActiveEditor(FCaretPos);
end;

{ TProjectLibraryDescriptor }

constructor TProjectLibraryDescriptor.Create;
begin
  inherited Create;
  Name:=ProjDescNameLibrary;
  Flags:=Flags-[pfMainUnitHasCreateFormStatements,pfMainUnitHasTitleStatement,pfMainUnitHasScaledStatement]
              +[pfUseDefaultCompilerOptions];
end;

function TProjectLibraryDescriptor.GetLocalizedName: string;
begin
  Result:=lisPckOptsLibrary;
end;

function TProjectLibraryDescriptor.GetLocalizedDescription: string;
begin
  Result:=lisLibraryProgramDescriptor;
end;

function TProjectLibraryDescriptor.InitProject(AProject: TLazProject): TModalResult;
var
  NewSource: String;
  MainFile: TLazProjectFile;
begin
  Result:=inherited InitProject(AProject);

  MainFile:=AProject.CreateProjectFile('project1.lpr');
  MainFile.IsPartOfProject:=true;
  AProject.AddFile(MainFile,false);
  AProject.MainFileID:=0;
  AProject.LazCompilerOptions.ExecutableType:=cetLibrary;

  // create program source
  NewSource:='''
  library Project1;

  {$mode unleashed}

  uses
    Classes
    { you can add units after this };

  begin

  end.
  '''+LineEnding+LineEnding;
  AProject.MainFile.SetSourceText(NewSource,true);

  AProject.LazCompilerOptions.UnitOutputDirectory:='lib'+PathDelim+'$(TargetCPU)-$(TargetOS)';
  AProject.LazCompilerOptions.TargetFilename:='project1';
  AProject.LazCompilerOptions.Win32GraphicApp:=false;
  AProject.LazCompilerOptions.RelocatableUnit:=true;
end;

function TProjectLibraryDescriptor.CreateStartFiles(AProject: TLazProject): TModalResult;
begin
  Result:=LazarusIDE.DoOpenEditorFile(AProject.MainFile.Filename,-1,-1,
                                      [ofProjectLoading,ofRegularFile]);
  SetCaretPosInActiveEditor(Point(3,10));
end;

{ TProjectStaticLibraryDescriptor }

constructor TProjectStaticLibraryDescriptor.Create;
begin
  inherited Create;
  Name:=ProjDescNameStaticLibrary;
  Flags:=Flags-[pfMainUnitHasCreateFormStatements,pfMainUnitHasTitleStatement,pfMainUnitHasScaledStatement]
              +[pfUseDefaultCompilerOptions];
end;

function TProjectStaticLibraryDescriptor.GetLocalizedName: string;
begin
  Result:=lisStaticLibrary;
end;

function TProjectStaticLibraryDescriptor.GetLocalizedDescription: string;
begin
  Result:=lisStaticLibraryProgramDescriptor;
end;

function TProjectStaticLibraryDescriptor.InitProject(AProject: TLazProject): TModalResult;
var
  NewSource: String;
  MainFile: TLazProjectFile;
  HostFile: TLazProjectFile;
begin
  Result:=inherited InitProject(AProject);

  MainFile:=AProject.CreateProjectFile('project1.lpr');
  MainFile.IsPartOfProject:=true;
  AProject.AddFile(MainFile,false);
  AProject.MainFileID:=0;
  AProject.LazCompilerOptions.ExecutableType:=cetLibrary;

  HostFile:=AProject.CreateProjectFile('host.c');
  HostFile.IsPartOfProject:=true;
  AProject.AddFile(HostFile,false);
  HostFile.SetSourceText('''
  // Build the library first (Ctrl+F9 in the IDE), then this program:
  //
  //   Windows:  gcc -s -o host.exe host.c project1.a
  //   Linux:    gcc -s -no-pie -o host host.c project1.a

  #include <stdio.h>

  void hello_init(void);
  void hello_done(void);
  int hello_sum(int a, int b);
  void hello_count(int n);

  int main(void) {
    hello_init();
    int r = hello_sum(2, 3);
    printf("C got %d\n", r);
    fflush(stdout);
    hello_count(5);
    hello_done();
    return 0;
  }
  '''+LineEnding,false);

  NewSource:='''
  library Project1;

  {$mode unleashed}

  uses {$ifdef UNIX}cthreads,{$endif} SysUtils;

  function sum(a, b: int32): int32; cdecl;
  begin
    {caret}write('sum of ', a, ' and ', b, '...');
    result := a+b;
    writeln(' is ', result);
  end;

  // a library thread prints n ticks, the call returns once it is done
  procedure count(n: int32); cdecl;
  begin
    var id := BeginThread(function(p: pointer): ptrint
    begin
      for var i := 1 to ptruint(p) do begin
        writeln('tick ', i);
        Sleep(500);
      end;
      result := 0;
    end, pointer(ptruint(n)));
    WaitForThreadTerminate(id, 0);
    CloseThread(id);
  end;

  // the host calls hello_init before anything else and hello_done at the end
  exports
    rtlInit name 'hello_init',
    rtlDone name 'hello_done',
    sum     name 'hello_sum',
    count   name 'hello_count';

  begin
  end.
  '''+LineEnding;
  FindCaretMarker(NewSource,FCaretX,FCaretY);
  NewSource:=StringReplace(NewSource,'{caret}','',[]);
  AProject.MainFile.SetSourceText(NewSource,false);

  AProject.LazCompilerOptions.UnitOutputDirectory:='lib'+PathDelim+'$(TargetCPU)-$(TargetOS)';
  AProject.LazCompilerOptions.TargetFilename:='project1';
  AProject.LazCompilerOptions.Win32GraphicApp:=false;
end;

function TProjectStaticLibraryDescriptor.CreateStartFiles(AProject: TLazProject): TModalResult;
var
  i: Integer;
  Opts: TLazCompilerOptions;
begin
  // set here: the default project options are loaded after InitProject and replace these
  for i:=0 to AProject.LazBuildModes.Count-1 do
  begin
    Opts:=AProject.LazBuildModes.BuildModes[i].LazCompilerOptions;
    Opts.ExecutableType:=cetLibrary;
    if Pos('-XA',Opts.CustomOptions)=0 then
      Opts.CustomOptions:=Trim(Opts.CustomOptions+' -XA');
  end;
  if AProject.FileCount>1 then
    LazarusIDE.DoOpenEditorFile(AProject.Files[1].Filename,-1,-1,
                                [ofProjectLoading,ofRegularFile]);
  Result:=LazarusIDE.DoOpenEditorFile(AProject.MainFile.Filename,-1,-1,
                                      [ofProjectLoading,ofRegularFile]);
  SetCaretPosInActiveEditor(Point(FCaretX,FCaretY));
end;

{ TProjectMinimalExecutableDescriptor }

constructor TProjectMinimalExecutableDescriptor.Create;
begin
  inherited Create;
  Name:=ProjDescNameMinimalExecutable;
  Flags:=Flags-[pfMainUnitHasCreateFormStatements,pfMainUnitHasTitleStatement,pfMainUnitHasScaledStatement]
              +[pfUseDefaultCompilerOptions];
end;

function TProjectMinimalExecutableDescriptor.GetLocalizedName: string;
begin
  Result:=lisMinimalExecutable;
end;

function TProjectMinimalExecutableDescriptor.GetLocalizedDescription: string;
begin
  Result:=lisMinimalExecutableProgramDescriptor;
end;

function TProjectMinimalExecutableDescriptor.InitProject(AProject: TLazProject): TModalResult;
var
  NewSource: String;
  MainFile: TLazProjectFile;
begin
  Result:=inherited InitProject(AProject);

  MainFile:=AProject.CreateProjectFile('project1.lpr');
  MainFile.IsPartOfProject:=true;
  AProject.AddFile(MainFile,false);
  AProject.MainFileID:=0;

  NewSource:='''
  program Project1;

  {$mode unleashed}
  {$entrypoint main}

  {$ifdef LINUX}
  uses syscall;
  {$endif}

  {$ifdef WINDOWS}
  const
    KERNEL32 = 'kernel32.dll';
    STD_INPUT_HANDLE = dword(-10);
    STD_OUTPUT_HANDLE = dword(-11);

  function GetStdHandle(nStdHandle: dword): THandle; stdcall; external KERNEL32 name 'GetStdHandle';
  function WriteFile(hFile: THandle; lpBuffer: pointer; nNumberOfBytesToWrite: dword; var lpNumberOfBytesWritten: dword; lpOverlapped: pointer): longbool; stdcall; external KERNEL32 name 'WriteFile';
  function ReadFile(hFile: THandle; lpBuffer: pointer; nNumberOfBytesToRead: dword; var lpNumberOfBytesRead: dword; lpOverlapped: pointer): longbool; stdcall; external KERNEL32 name 'ReadFile';
  procedure ExitProcess(uExitCode: dword); stdcall; external KERNEL32 name 'ExitProcess';

  procedure print(s: pchar);
  begin
    WriteFile(GetStdHandle(STD_OUTPUT_HANDLE), s, length(s), _, nil);
  end;

  // keeps the console window open when the program is started by double click
  procedure waitForEnter;
  var
    buf: array[256] of ansichar;
  begin
    ReadFile(GetStdHandle(STD_INPUT_HANDLE), @buf[0], sizeof(buf), _, nil);
  end;

  procedure quit(code: dword);
  begin
    ExitProcess(code);
  end;
  {$endif}

  {$ifdef LINUX}
  const
    STDOUT = 1;

  procedure print(s: pchar);
  begin
    Do_SysCall(syscall_nr_write, STDOUT, ptrint(s), length(s));
  end;

  procedure quit(code: dword);
  begin
    Do_SysCall(syscall_nr_exit_group, code);
  end;
  {$endif}

  // the program starts here: no runtime setup runs before it, so there is
  // no heap, no writeln and no managed types until rtlInit is called
  procedure main;
  begin
    {caret}print('hello!'#10);
    {$ifdef WINDOWS}waitForEnter;{$endif}
    quit(0);
  end;

  begin
  end.
  '''+LineEnding;
  FindCaretMarker(NewSource,FCaretX,FCaretY);
  NewSource:=StringReplace(NewSource,'{caret}','',[]);
  AProject.MainFile.SetSourceText(NewSource,false);

  AProject.LazCompilerOptions.UnitOutputDirectory:='lib'+PathDelim+'$(TargetCPU)-$(TargetOS)';
  AProject.LazCompilerOptions.TargetFilename:='project1';
  AProject.LazCompilerOptions.Win32GraphicApp:=false;
end;

function TProjectMinimalExecutableDescriptor.CreateStartFiles(AProject: TLazProject): TModalResult;
begin
  Result:=LazarusIDE.DoOpenEditorFile(AProject.MainFile.Filename,-1,-1,
                                      [ofProjectLoading,ofRegularFile]);
  SetCaretPosInActiveEditor(Point(FCaretX,FCaretY));
end;

{ TProjectWinAPIApplicationDescriptor }

constructor TProjectWinAPIApplicationDescriptor.Create;
begin
  inherited Create;
  Name:=ProjDescNameWinAPIApplication;
  Flags:=Flags-[pfMainUnitHasCreateFormStatements,pfMainUnitHasTitleStatement,pfMainUnitHasScaledStatement]
              +[pfUseDefaultCompilerOptions];
end;

function TProjectWinAPIApplicationDescriptor.GetLocalizedName: string;
begin
  Result:=lisWinAPIApplication;
end;

function TProjectWinAPIApplicationDescriptor.GetLocalizedDescription: string;
begin
  Result:=lisWinAPIApplicationProgramDescriptor;
end;

function TProjectWinAPIApplicationDescriptor.InitProject(AProject: TLazProject): TModalResult;
var
  NewSource: String;
  MainFile: TLazProjectFile;
begin
  Result:=inherited InitProject(AProject);

  MainFile:=AProject.CreateProjectFile('project1.lpr');
  MainFile.IsPartOfProject:=true;
  AProject.AddFile(MainFile,false);
  AProject.MainFileID:=0;
  AProject.UseManifest:=true;
  (AProject as TProject).ProjResources.XPManifest.DpiAware := xmdaTrue;

  NewSource:='''
  program Project1;

  {$mode unleashed}
  {$apptype gui}

  uses Windows;

  const
    CLASS_NAME = 'MainWindow';

  function windowProc(wnd: HWND; code: UINT; wp: WPARAM; lp: LPARAM): LRESULT; stdcall;
  begin
    case code of
      WM_PAINT: begin
        var ps: TPaintStruct;
        var r: TRect;
        var dc := BeginPaint(wnd, ps);
        GetClientRect(wnd, r);
        {caret}DrawText(dc, 'hello!', -1, r, DT_SINGLELINE or DT_CENTER or DT_VCENTER);
        EndPaint(wnd, ps);
        exit(0);
      end;
      WM_DESTROY: begin
        PostQuitMessage(0);
        exit(0);
      end;
    end;
    result := DefWindowProc(wnd, code, wp, lp);
  end;

  begin
    var wc := default(TWndClass);
    wc.style := CS_HREDRAW or CS_VREDRAW;
    wc.lpfnWndProc := @windowProc;
    wc.hInstance := HInstance;
    wc.hCursor := LoadCursor(0, IDC_ARROW);
    wc.hbrBackground := HBRUSH(COLOR_WINDOW+1);
    wc.lpszClassName := CLASS_NAME;
    RegisterClass(wc);

    CreateWindow(CLASS_NAME, 'Window', WS_OVERLAPPEDWINDOW or WS_VISIBLE, CW_USEDEFAULT, CW_USEDEFAULT, 640, 400, 0, 0, HInstance, nil);

    var m: TMsg;
    while GetMessage(m, 0, 0, 0) do begin
      TranslateMessage(m);
      DispatchMessage(m);
    end;
  end.
  '''+LineEnding;
  FindCaretMarker(NewSource,FCaretX,FCaretY);
  NewSource:=StringReplace(NewSource,'{caret}','',[]);
  AProject.MainFile.SetSourceText(NewSource,false);

  AProject.LazCompilerOptions.UnitOutputDirectory:='lib'+PathDelim+'$(TargetCPU)-$(TargetOS)';
  AProject.LazCompilerOptions.TargetFilename:='project1';
  AProject.LazCompilerOptions.Win32GraphicApp:=true;
end;

function TProjectWinAPIApplicationDescriptor.CreateStartFiles(AProject: TLazProject): TModalResult;
begin
  Result:=LazarusIDE.DoOpenEditorFile(AProject.MainFile.Filename,-1,-1,
                                      [ofProjectLoading,ofRegularFile]);
  SetCaretPosInActiveEditor(Point(FCaretX,FCaretY));
end;

end.

