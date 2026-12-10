//
//  LinearSlider.swift
//

import UIKit

// MARK: Linear Slider

@IBDesignable class Button: UIControl {
    
    func DegreesToRadians (_ value:Double) -> Double {
        return value * .pi / 180.0
    }
    
    func RadiansToDegrees (_ value:Double) -> Double {
        return value * 180.0 / .pi
    }
    
    func Square (_ value:CGFloat) -> CGFloat {
        return value * value
    }
    
    struct Config {
        static let BOTTOM_MULT:Double = 0.12
        static let INSET_DIVIDER:CGFloat = 12
        static let FONT_DIVIDER:CGFloat = 6/3
        static let HANDLE_DIVIDER:CGFloat = 7
        static let RADIUS_DIVIDER:CGFloat = 10
        static let BACKGROUND_DIVIDER:CGFloat = 6/3
        static let FOREGROUND_DIVIDER:CGFloat = 8
        static let DIFF_DIVIDER:CGFloat = 1.0
    }

    var startLocation:CGPoint = CGPoint(x: 0.0, y: 0.0)
    var textField:UITextField?
    var color:UIColor = UIColor(red: 0.0, green: 0.6, blue: 0.8, alpha: 0.75)
    var widthInset:CGFloat = CGFloat(0.0)
    var heightInset:CGFloat = CGFloat(0.0)
    var labelField:UITextField?
    @IBInspectable var labelText:String = ""
    var myHeight:CGFloat = CGFloat(0.0)
    var myWidth:CGFloat = CGFloat(0.0)
    @IBInspectable var pushed:Bool = false
    
    func myInit() {
        self.backgroundColor = UIColor.clear
        self.isOpaque = true
        
        widthInset = frame.size.width/Config.INSET_DIVIDER
        heightInset = frame.size.height/Config.INSET_DIVIDER
        
        // Value text field
        //Define the Font
        let font = UIFont(name: "Avenir", size: (self.frame.size.height/1.2/*-2*widthInset*/)/Config.FONT_DIVIDER)
        //Calculate font size needed to display 3 numbers
        let str = "0.00" as NSString
        let fontSize = str.size(withAttributes: convertToOptionalNSAttributedStringKeyDictionary([convertFromNSAttributedStringKey(NSAttributedString.Key.font):font!]))
        
        // Label text field
        //Using a TextField area we can easily modify the control to get user input from this field
        let labelFieldRect = CGRect(
                x: widthInset,
                y: (frame.size.height - fontSize.height)/2.0,
                width: frame.size.width-2*widthInset, height: fontSize.height);
        
        if (labelField == nil) {
            labelField = UITextField()
            addSubview(labelField!)
        }
        labelField?.frame = labelFieldRect
        labelField?.backgroundColor = UIColor.clear
        labelField?.textColor = UIColor(white: 1.0, alpha: 0.8)
        labelField?.textAlignment = .center
        labelField?.font = font
        labelField?.text = labelText
        labelField?.isUserInteractionEnabled = false
    }
    
    override init(frame: CGRect) {
        print("frame")
        super.init(frame: frame)
        //myInit()
    }
    
    override func prepareForInterfaceBuilder() {
        //myInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        //print("coder")
        super.init(coder: aDecoder)
        //myInit()
    }
    
    override func layoutSubviews() {
        if (frame.size.width != myWidth || frame.size.height != myHeight) {
            myInit()
            myWidth = frame.size.width
            myHeight = frame.size.height
        }
    }
    
    override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        super.endTracking(touch, with: event)
        if (isTouchInside) {
            pushed = !pushed
            self.sendActions(for: UIControl.Event.valueChanged)
            setNeedsDisplay()
        }
    }
    
    //Use the draw rect to draw the Background, the Circle and the Handle
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        let ctx = UIGraphicsGetCurrentContext()
        
        
        /** Draw the Background **/
        
        //CGContextAddArc(ctx, CGFloat(self.frame.size.width/2.0), CGFloat(self.frame.size.height / 2.0), radius, CGFloat(Config.BOTTOM_MULT*2*.pi + .pi/2), CGFloat((1.0 - Config.BOTTOM_MULT)*2*.pi + .pi/2), 0)
        let bgpoints = [CGPoint(x:widthInset, y:self.frame.height/2), CGPoint(x:self.frame.width-widthInset, y:self.frame.height/2)]
        ctx?.addLines(between: bgpoints)
        UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0).set()
        
        ctx?.setLineWidth(1.3*(frame.size.height/1.1/*-2*widthInset*/)/Config.BACKGROUND_DIVIDER)
        ctx?.setLineCap(CGLineCap.butt)
        
        ctx?.drawPath(using: CGPathDrawingMode.stroke)
        
        if (pushed == true) {
            /** Draw the inside **/
            let myInset = widthInset + 0.1*1.3*(myHeight/1.3/*-2*widthInset*/)/Config.BACKGROUND_DIVIDER
            let fgpoints = [CGPoint(x:myInset,
                                    y:self.frame.height/2),
                            CGPoint(x:myInset + self.frame.width-2*myInset,
                                    y:self.frame.height/2)]
            ctx?.addLines(between: fgpoints)
            //let myColor = color.colorWithAlphaComponent(0.5 + 0.5*CGFloat(Float(integerValue)/Float(integerMax-integerMin)))
            color.set()
            
            ctx?.setLineWidth(1.3*(frame.size.height/1.3/*-2*widthInset*/)/Config.BACKGROUND_DIVIDER)
            ctx?.setLineCap(CGLineCap.butt)
            
            ctx?.drawPath(using: CGPathDrawingMode.stroke)
        }
    }
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertToOptionalNSAttributedStringKeyDictionary(_ input: [String: Any]?) -> [NSAttributedString.Key: Any]? {
	guard let input = input else { return nil }
	return Dictionary(uniqueKeysWithValues: input.map { key, value in (NSAttributedString.Key(rawValue: key), value)})
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertFromNSAttributedStringKey(_ input: NSAttributedString.Key) -> String {
	return input.rawValue
}
