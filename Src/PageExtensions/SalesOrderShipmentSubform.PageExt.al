pageextension 50054 "QIX SalesOrderShipmentSubform" extends "Sales Order Shipment Subform"
{
    // AXVB - no tag exists
    //   2004/11/01 - new control added to the form to show the Tax Area Code
    layout
    {
        addafter(Description)
        {
            field("QIX Tax Area Code"; "Tax Area Code")
            {
                ApplicationArea = All;
            }
        }
    }
}

