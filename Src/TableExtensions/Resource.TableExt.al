tableextension 50017 "QIX Resource" extends Resource
{
    // AX00031LEL   - Handheld Integration
    //   2007/06/20 - Added new field 23025975 Processed (Boolean)
    //              - Added new key: Processed
    //              - Added code to set Processed to FALSE if record is modified
    //   2007/07/26 - Added code to record the deletion of a record so that this could
    //                be communicated to Beltek
    fields
    {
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


    trigger OnDelete()
    var
        lrecBeltekDeleted: Record "QIX BelTek Deleted Objects";
    begin
        //<AXLEL>
        //Need to record this in the BelTekDeletedObjects table
        lrecBeltekDeleted."Table ID" := DATABASE::Item;
        lrecBeltekDeleted."No." := Rec."No.";
        if not lrecBeltekDeleted.Insert then;
        //</AXLEL>
    end;


    trigger OnModify()
    begin
        //<AX00031LEL>
        "QIX Processed" := false;
        //</AX00031LEL>
    end;

    var
        lrecBeltekDeleted: Record "QIX BelTek Deleted Objects";
}

