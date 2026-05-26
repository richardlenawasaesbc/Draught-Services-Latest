tableextension 50008 "QIX Inventory Buffer" extends "Inventory Buffer"
{
    // AXJST00040 - Payment Journal Export
    //   11/22/04 - Added new fields Year, Period, Currency, Posting Date, Description, Bold Entry
    //              to faciliate payment Journal Export
    fields
    {
        field(50000; "QIX Year"; Integer)
        {
            Caption = 'Year';
            Description = 'AXJST00040';
        }
        field(50001; "QIX Period"; Integer)
        {
            Caption = 'Period';
            Description = 'AXJST00040';
        }
        field(50002; "QIX Currency Code"; Code[10])
        {
            Caption = 'Currency Code';
            Description = 'AXJST00040';
        }
        field(50003; "QIX Posting Date"; Date)
        {
            Caption = 'Posting Date';
            Description = 'AXJST00040';
        }
        field(50004; "QIX Description"; Text[50])
        {
            Caption = 'Description';
            Description = 'AXJST00040';
        }
        field(50005; "QIX Bold Entry"; Boolean)
        {
            Caption = 'Bold Entry';
            Description = 'AXJST00040';
        }
    }
}

