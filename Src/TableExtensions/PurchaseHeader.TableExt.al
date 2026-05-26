tableextension 50013 "QIX Purchase Header" extends "Purchase Header"
{
    // AXJST00021 - Approved By on Purchase Order
    //   09/01/04 - Added new fields Approved By and Approved Date
    // 
    // AX00031LEL   - Handheld Integration
    //   2007/07/30 - Added new field 23025975 Processed (Boolean)
    //              - Added new key: Processed
    //              - Added code to set Processed to FALSE if record is modified
    fields
    {
        field(50000; "QIX Approved By"; Code[50])
        {
            Caption = 'Approved By';
            Description = 'AXJST00021';
            TableRelation = "User Setup";
        }
        field(50001; "QIX Approval Date"; Date)
        {
            Caption = 'Approval Date';
            Description = 'AXJST00021';
        }
        field(70015; "QIX Processed"; Boolean)
        {
            Caption = 'Processed';
            Description = 'AX00031LEL';
        }
    }
    keys
    {
        key(QIX1; "QIX Processed")
        {
        }
    }
}

