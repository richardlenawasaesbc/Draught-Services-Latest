report 50005 "QIX Item Label via Buffer Test"
{
    // AX00036SHR
    //   20070814 - New report for label printing currently accessed from Posted Receipt form and Phys. Inv. Journal
    //            - Report should be set to always print to appropriate printer, in Printer Selection table
    //            - Any layout changes shoudl also be done in report 50003
    // UPG2015 23/05/2015 1CF_MBE Upgrade to NAV2015
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/ItemLabelviaBufferTest.rdlc';

    Caption = 'Item Label via Buffer';
    PreviewMode = PrintLayout;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem("Item Buffer"; "QIX Item Buffer")
        {
            RequestFilterFields = "Item No.";
            column(Item_Buffer_ID; Item_Buffer_ID)
            {
            }
            dataitem(No; "Integer")
            {
                DataItemTableView = SORTING(Number);
                column(No_ID; No_ID)
                {
                }
                dataitem(CopyLoop; "Integer")
                {
                    DataItemTableView = SORTING(Number);
                    column(CopyLoop_ID; CopyLoop_ID)
                    {
                    }
                    column(grecItem_Description; grecItem.Description)
                    {
                    }
                    column(grecItem__No__; grecItem."No.")
                    {
                    }
                    column(grecItem__No_______; '*' + grecItem."No." + '*')
                    {
                    }
                    column(grecItem__Base_Unit_of_Measure_; grecItem."Base Unit of Measure")
                    {
                    }
                    column(grecItem__Description_2_; grecItem."Description 2")
                    {
                    }

                    trigger OnAfterGetRecord()
                    begin
                        CopyLoop_ID += 1;
                    end;

                    trigger OnPreDataItem()
                    begin
                        Clear(CopyLoop_ID);
                        SetRange(Number, 1, gintNoCopiesToPrint);
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    No_ID += 1;
                    gintNoCopiesToPrint := "Item Buffer"."Quantity to Print";
                    grecItem.Get("Item Buffer"."Item No.");
                end;

                trigger OnPreDataItem()
                begin
                    Clear(No_ID);
                    SetRange(Number, 1);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Item_Buffer_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Item_Buffer_ID);
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(NoOfCopies; NoOfCopies)
                    {
                        Caption = 'Default Number of Copies';
                        ApplicationArea = All;
                    }
                }
            }
        }

        actions
        {
        }
    }

    labels
    {
    }

    var
        grecItem: Record Item;
        gintNoCopiesToPrint: Integer;
        NoOfCopies: Integer;
        CopyNo: Integer;
        gText001: Label 'Item No. filter must not be bank.';
        gintILECount: Integer;
        gdlgWindow: Dialog;
        gText002: Label 'Please enter the number of labels you would like for:\%1\%2';
        gtxtDialogText: Text[250];
        Item_Buffer_ID: Integer;
        No_ID: Integer;
        CopyLoop_ID: Integer;

    procedure PrintItem()
    begin
    end;

    procedure InitializeRequestedCopies(NewNoOfCopies: Integer)
    begin
        NoOfCopies := NewNoOfCopies;
    end;

    procedure InitializeVariables(pcodItemNo: Code[20]; pintNoCopies: Integer)
    begin
        grecItem."No." := pcodItemNo;
    end;
}

