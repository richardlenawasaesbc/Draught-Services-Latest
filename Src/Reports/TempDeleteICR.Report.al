report 50091 "QIX Temp Delete ICR"
{
    Caption = 'Temp Delete ICR';
    ProcessingOnly = true;

    dataset
    {
        dataitem("Integer"; "Integer")
        {
            MaxIteration = 1;

            trigger OnAfterGetRecord()
            begin
                ICR.Reset;
                ICR.SetRange("Item No.", '01671');
                ICR.SetRange("Unit of Measure", '');
                if ICR.FindSet then
                    repeat
                        ICR2 := ICR;
                        //"Item No.","Variant Code","Unit of Measure","Cross-Reference Type","Cross-Reference Type No.","Cross-Reference No."
                        ICR2.Rename(ICR."Item No.", ICR."Variant Code", 'SP-OR', ICR."Cross-Reference Type", ICR."Cross-Reference Type No.", ICR."Cross-Reference No.");
                    until ICR.Next = 0;
            end;
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }

    labels
    {
    }

    var
        ICR: Record "Item Cross Reference";
        ICR2: Record "Item Cross Reference";
}

