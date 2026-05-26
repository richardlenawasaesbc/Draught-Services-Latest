pageextension 50052 "QIX Sales Order List" extends "Sales Order List"
{
    // 20160531 QIX-001608 AKB: Added Page Action Group "Credit Card Payment"
    //                          Added Page Actions "Complete Pre-Authorized Payment", "Set Manual Payment"
    // 20161021 QIX-001608 AKB: Add page update to Page Action, "Complete Pre-Authorized Payment"
    //                          Added Page Action, Nav-to-Net Web Order Detail
    //                          Added fields "Deposit Entry No.", "Deposit Amount Applied", "Your Reference"
    //                          Added flowfields "CC PreAuth Amount", "CC PreAuth Status", "CC PreAuth Date", "CC PreAuth Time"
    layout
    {
        addafter("External Document No.")
        {
            field("QIX Your Reference"; "Your Reference")
            {
                Caption = 'P.O. Number';
                ApplicationArea = All;
            }
        }
        addafter("Job Queue Status")
        {
            field("QIX Deposit Entry No."; "QIX Deposit Entry No.")
            {
                ApplicationArea = All;
            }
            field("QIX Deposit Amount Applied"; "QIX Deposit Amount Applied")
            {
                ApplicationArea = All;
            }
        }
    }
    actions
    {
        addbefore("F&unctions")
        {
            group("QIX Web Credit Card Payment")
            {
                Caption = 'Web Credit Card Payment';
                Image = AuthorizeCreditCard;

                action("QIX Complete Pre-Authorized Payment")
                {
                    ApplicationArea = All;
                    Caption = 'Complete Pre-Authorized Payment';
                    Image = Payment;
                    Promoted = true;
                    PromotedCategory = Category4;
                    PromotedIsBig = true;

                    trigger OnAction()
                    var
                        BeanstreamWebServiceHandler: Codeunit "QIX Sales Order Web Serv Hndl";
                    begin
                        //<QIX02.01.02AKB>
                        TestField(Status, Status::Released);
                        with BeanstreamWebServiceHandler do begin
                            SetShowErrors(true);
                            if CheckWebOrderDetail(Rec) then
                                Run(Rec);
                        end;
                        CurrPage.Update(false);
                    end;
                }
                action("QIX Set Manual Payment")
                {
                    ApplicationArea = All;
                    Caption = 'Set Manual Payment';
                    Image = PaymentJournal;

                    trigger OnAction()
                    var
                        BeanstreamWebServiceHandler: Codeunit "QIX Sales Order Web Serv Hndl";
                    begin
                        TestField(Status, Status::Released);
                        with BeanstreamWebServiceHandler do begin
                            SetShowErrors(true);
                            SetWebOrderDetailManual(Rec);
                        end;
                    end;
                }
            }
        }
    }
}

