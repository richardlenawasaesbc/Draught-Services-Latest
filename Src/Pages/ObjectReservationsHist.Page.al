page 95601 "QIX Object Reservations Hist."
{
    AutoSplitKey = true;
    Caption = 'Object Reservations History';
    DelayedInsert = true;
    Editable = false;
    PageType = List;
    SourceTable = "QIX Object Reservations Hist.";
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
        }
    }

    actions
    {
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

