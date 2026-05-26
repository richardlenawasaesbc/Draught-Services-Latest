table 95600 "QIX Object Reservations"
{
    // QIX01.01.01 02/06/15 1CF_MBE Upgrade to NAV2015
    //                              Field "Used By" code 20 changed to code 50 and TableRelation changed to User."User name"

    Caption = 'Object Reservations';
    DataPerCompany = false;
    LookupPageID = "QIX Object Reservations";

    fields
    {
        field(10; Type; Option)
        {
            Caption = 'Type';
            InitValue = "Table";
            OptionCaption = ' ,Table,Form,Report,Dataport,Codeunit';
            OptionMembers = " ","Table",Form,"Report",Dataport,"Codeunit";
        }
        field(20; ID; Integer)
        {
            Caption = 'ID';
            TableRelation = Object.ID WHERE(Type = FIELD(Type));
        }
        field(25; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }
        field(30; "In Use"; Boolean)
        {
            Caption = 'In Use';
            Editable = false;
        }
        field(40; Name; Text[30])
        {
            CalcFormula = Lookup(Object.Name WHERE(Type = FIELD(Type),
                                                    ID = FIELD(ID)));
            Caption = 'Name';
            Editable = false;
            FieldClass = FlowField;
        }
        field(60; "Used By"; Code[50])
        {
            Caption = 'Used By';
            Editable = false;
            TableRelation = User."User Name";
        }
        field(70; "Start Date/Time"; Text[30])
        {
            Caption = 'Start Date/Time';
            Editable = false;
        }
        field(80; "End Date/Time"; Text[30])
        {
            Caption = 'End Date/Time';
            Editable = false;
        }
        field(90; Changes; Text[250])
        {
            Caption = 'Changes';
        }
    }

    keys
    {
        key(Key1; Type, ID, "Line No.")
        {
            Clustered = true;
        }
        key(Key2; "In Use", "Used By", Type, ID)
        {
        }
        key(Key3; "Line No.")
        {
        }
    }

    fieldgroups
    {
    }

    trigger OnDelete()
    begin
        /*IF "Used By" <> UPPERCASE(USERID) THEN
          ERROR('Cannot delete objects reserved by other users.');
        
        TESTFIELD("In Use",TRUE);
        */

    end;

    trigger OnInsert()
    var
        lrecObjRes: Record "QIX Object Reservations";
    begin
        // Check that object is not reserved by any other users
        lrecObjRes.SetRange(Type, Type);
        lrecObjRes.SetRange(ID, ID);
        lrecObjRes.SetRange("In Use", true);
        if lrecObjRes.Find('-') then
            Error('%1 no %2 is In use by %3.', Type, ID, lrecObjRes."Used By");

        lrecObjRes.Reset;
        lrecObjRes.SetCurrentKey("Line No.");
        if lrecObjRes.Find('+') then
            "Line No." := lrecObjRes."Line No." + 10000
        else
            "Line No." := 10000;
        "In Use" := true;
        "Used By" := UpperCase(UserId);
        "Start Date/Time" := Format(Today, 0, '<Day,2>-<Month text,3>-<Year>') + ' @ ' + Format(Time, 0, '<Hours>:<Minutes,2>');
    end;

    trigger OnRename()
    begin
        Error('Cannot rename %1', TableCaption);
    end;
}

