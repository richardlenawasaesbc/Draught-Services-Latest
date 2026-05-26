page 95600 "QIX Object Reservations"
{
    Caption = 'Object Reservations';
    DelayedInsert = true;
    PageType = List;
    SourceTable = "QIX Object Reservations";
    SourceTableView = SORTING("In Use", "Used By", Type, ID);

    layout
    {
        area(content)
        {
            repeater(Control1)
            {
                ShowCaption = false;
                field(Type; Type)
                {
                    ApplicationArea = All;
                }
                field(ID; ID)
                {
                    LookupPageID = Objects;
                    ApplicationArea = All;
                }
                field(Name; Name)
                {
                    ApplicationArea = All;
                }
                field("In Use"; "In Use")
                {
                    ApplicationArea = All;
                }
                field("Used By"; "Used By")
                {
                    LookupPageID = Users;
                    ApplicationArea = All;
                }
                field("Start Date/Time"; "Start Date/Time")
                {
                    ApplicationArea = All;
                }
                field("End Date/Time"; "End Date/Time")
                {
                    ApplicationArea = All;
                }
                field(Changes; Changes)
                {
                    ApplicationArea = All;
                }
            }
            label(Control1000000000)
            {
                CaptionClass = Text19071156;
                ShowCaption = false;
                Style = Strong;
                StyleExpr = TRUE;
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(navigation)
        {
            group(Reservation)
            {
                Caption = 'Reservation';
                action(History)
                {
                    Caption = 'History';
                    RunObject = Page "QIX Object Reservations Hist.";
                    ShortCutKey = 'F9';
                    ApplicationArea = All;
                }
            }
            group("&Functions")
            {
                Caption = '&Functions';
                action("Check Out")
                {
                    Caption = 'Check Out';
                    ShortCutKey = 'F5';
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        if "Used By" <> UpperCase(UserId) then
                            Error('Cannot check out objects reserved by other users.');


                        // Modify the reservation line
                        MarkedOnly(true);
                        if Find('-') then begin
                            repeat
                                Mark(false);
                                if "In Use" then begin
                                    "In Use" := false;
                                    "End Date/Time" := Format(Today, 0, '<Day,2>-<Month text,3>-<Year>') + ' @ ' + Format(Time, 0, '<Hours>:<Minutes,2>');
                                    Modify;
                                end else begin
                                    MarkedOnly(false);
                                    Error('%1 %2 already checked out.', Type, ID);
                                end;
                            until Next = 0;
                        end;

                        MarkedOnly(false);
                        CurrPage.Update;
                    end;
                }
                separator(Action1000000013)
                {
                }
                action(Archive)
                {
                    Caption = 'Archive';
                    ShortCutKey = 'F7';
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        TypeOnFormat;
        IDOnFormat;
        NameOnFormat;
        UsedByOnFormat;
        StartDateTimeOnFormat;
        EndDateTimeOnFormat;
        ChangesOnFormat;
    end;

    var
        Text19071156: Label 'To Check Out multiple files press Ctrl+F1';

    local procedure IDOnAfterInput(var Text: Text[1024])
    var
        lrecObject: Record "Object";
        lintTest: Integer;
        ltxtString: Text[260];
        lintCounter: Integer;
        lblnLastWasSpace: Boolean;
    begin
        if StrLen(Text) > 0 then
            if not Evaluate(lintTest, Text) then begin
                //A non-numeric value was entered.  First, need to ensure all words start with capitals.
                lblnLastWasSpace := true;
                for lintCounter := 1 to StrLen(Text) do begin
                    if lblnLastWasSpace then begin
                        if CopyStr(Text, lintCounter, 1) <> ' ' then
                            ltxtString := ltxtString + UpperCase(CopyStr(Text, lintCounter, 1))
                        else
                            ltxtString := ltxtString + CopyStr(Text, lintCounter, 1);
                    end else
                        ltxtString := ltxtString + CopyStr(Text, lintCounter, 1);
                    if (CopyStr(Text, lintCounter, 1) = ' ') or
                       (CopyStr(Text, lintCounter, 1) = '/') or
                       (CopyStr(Text, lintCounter, 1) = '-') or
                       (CopyStr(Text, lintCounter, 1) = '&') then
                        lblnLastWasSpace := true
                    else
                        lblnLastWasSpace := false;
                end;

                lrecObject.Reset;
                lrecObject.SetRange(Type, Type);
                lrecObject.SetRange(Name, ltxtString);
                if lrecObject.Find('-') then
                    Text := Format(lrecObject.ID)
                else begin
                    lrecObject.SetFilter(Name, ltxtString + '*');
                    if lrecObject.Find('-') then
                        Text := Format(lrecObject.ID);
                end;
            end;
    end;

    local procedure TypeOnFormat()
    begin
        if not "In Use" and ("Used By" <> '') then;
    end;

    local procedure IDOnFormat()
    begin
        if not "In Use" and ("Used By" <> '') then;
    end;

    local procedure NameOnFormat()
    begin
        if not "In Use" then;
    end;

    local procedure UsedByOnFormat()
    begin
        if not "In Use" then;
    end;

    local procedure StartDateTimeOnFormat()
    begin
        if not "In Use" then;
    end;

    local procedure EndDateTimeOnFormat()
    begin
        if not "In Use" then;
    end;

    local procedure ChangesOnFormat()
    begin
        if not "In Use" then;
    end;
}

