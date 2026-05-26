report 50003 "QIX Item Label"
{
    // AX00036SHR
    //   20070814 - New report for printing labels.
    //            - Report should be set to always print to appropriate printer, in Printer Selection table
    //            - Any layout changes shoudl also be done in report 50004
    // UPG2015 23/05/2015 1CF_MBE Upgrade to NAV2015
    // 
    // QIX01.01.10 20151214 CST - change the width/height for the report from 21.59cm/27.94cm to 7.62cm/5.08cm
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/ItemLabel.rdlc';

    Caption = 'Item Label';
    PreviewMode = PrintLayout;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.";
            column(Item_ID; Item_ID)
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
                    gintNoCopiesToPrint := NoOfCopies;

                    grecItem.Get(Item."No.");
                    if NoOfCopies = 0 then begin

                        gtxtDialogText := StrSubstNo(gText002,
                          grecItem.FieldCaption("No.") + ':  ' + grecItem."No.",
                          grecItem.FieldCaption(Description) + ':  ' + grecItem.Description);
                        CLEAR(DialNoOfCopies);
                        DialNoOfCopies.SetPageText(gtxtDialogText);
                        If (DialNoOfCopies.RUNMODAL = Action::OK) then
                            IntNoOfCopies := DialNoOfCopies.GetNoOfCopies;
                    end;
                end;

                trigger OnPreDataItem()
                begin
                    Clear(No_ID);
                    SetRange(Number, 1);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Item_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Item_ID);
                if GetFilter("No.") = '' then
                    Error(gText001);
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

    trigger OnInitReport()
    begin
        NoOfCopies := 1;
    end;

    var
        grecItem: Record Item;
        gintNoCopiesToPrint: Integer;
        NoOfCopies: Integer;
        CopyNo: Integer;
        gText001: Label 'Item No. filter must not be bank.';
        gintILECount: Integer;
        gText002: Label 'Please enter the number of labels you would like for:\%1\%2';
        gtxtDialogText: Text[250];
        Item_ID: Integer;
        No_ID: Integer;
        CopyLoop_ID: Integer;
        DialNoOfCopies: Page "QIX Dial No Of Copies";
        IntNoOfCopies: Integer;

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

