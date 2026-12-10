//
//  CircularSlider.swift
//  TB_CustomControlsSwift
//
//  Created by Yari D'areglia on 03/11/14.
//  Copyright (c) 2014 Yari D'areglia. All rights reserved.
//

import UIKit

// MARK: Circular Slider

@IBDesignable class CircularSlider: UIControl {
    
    func DegreesToRadians (_ value:Double) -> Double {
        return value * Double.pi / 180.0
    }
    
    func RadiansToDegrees (_ value:Double) -> Double {
        return value * 180.0 / Double.pi
    }
    
    func Square (_ value:CGFloat) -> CGFloat {
        return value * value
    }
    
    struct Config {
        static let BOTTOM_MULT:Double = 0.12
        static let INSET_DIVIDER:CGFloat = 10
        static let FONT_DIVIDER:CGFloat = 6
        static let HANDLE_DIVIDER:CGFloat = 7
        static let RADIUS_DIVIDER:CGFloat = 10
        static let BACKGROUND_DIVIDER:CGFloat = 6
        static let FOREGROUND_DIVIDER:CGFloat = 8
        static let DIFF_DIVIDER:CGFloat = 0.8
    }

    var startLocation:CGPoint = CGPoint(x: 0.0, y: 0.0)
    var textField:UITextField?
    @IBInspectable var stepped:Bool = false
    @IBInspectable var knobValue:Float = 0.75
    @IBInspectable var integerValue:Int = 1
    @IBInspectable var integerMin:Int = 0
    @IBInspectable var integerMax:Int = 5
    var color:UIColor = UIColor(red: 0.0, green: 0.6, blue: 0.8, alpha: 1.0)
    var widthInset:CGFloat = CGFloat(0.0)
    var heightInset:CGFloat = CGFloat(0.0)
    var labelField:UITextField?
    @IBInspectable var labelText:String = "Mix"
    @IBInspectable var unitsText:String = ""
    var displayText:String = "1.0"
    var myHeight:CGFloat = CGFloat(0.0)
    var myWidth:CGFloat = CGFloat(0.0)
    var touched:Bool = false
    @IBInspectable var zeroCenter:Bool = false
    @IBInspectable var displayWaveform:Bool = false
    var strokeLayer: CAShapeLayer?
    var tri_waveform: Double = 0.5
    var saw_waveform: Double = 0.0
    var pwm_waveform: Double = 0.0
    
    func myInit() {
        self.backgroundColor = UIColor.clear
        self.isOpaque = true
        
        widthInset = frame.size.width/Config.INSET_DIVIDER
        heightInset = frame.size.height/Config.INSET_DIVIDER
        
        // Value text field
        //Define the Font
        let font = UIFont(name: "Avenir", size: (self.frame.size.width-2*widthInset)/Config.FONT_DIVIDER)
        //Calculate font size needed to display 3 numbers
        let str = "0.00" as NSString
        let fontSize = str.size(withAttributes: convertToOptionalNSAttributedStringKeyDictionary([convertFromNSAttributedStringKey(NSAttributedString.Key.font):font!]))
        
        //Using a TextField area we can easily modify the control to get user input from this field
        let textFieldRect = CGRect(
            x: widthInset,
            y: (frame.size.height - fontSize.height) / 2.0,
            width: frame.size.width-2*widthInset, height: fontSize.height);
        if (textField == nil) {
            textField = UITextField()
            addSubview(textField!)
        }
        textField?.frame = textFieldRect
        textField?.backgroundColor = UIColor.clear
        textField?.textColor = UIColor(white: 1.0, alpha: 0.8)
        textField?.textAlignment = .center
        textField?.font = font
        textField?.text = "\(displayText)"
        textField?.isUserInteractionEnabled = false
        if (displayWaveform) {
            textField?.isHidden = true
        }
        
        // Label text field
        //Using a TextField area we can easily modify the control to get user input from this field
        let labelFieldRect = CGRect(
            x: widthInset,
            y: (frame.size.height - fontSize.height) / 2.0 + (frame.size.height-2*heightInset)/3.5,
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
        
        strokeLayer = strokeLayer ?? {
            let strokeLayer = CAShapeLayer()
            strokeLayer.strokeColor = UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.8).cgColor
            strokeLayer.backgroundColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 0.0).cgColor
            strokeLayer.fillColor = UIColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 0.0).cgColor
            strokeLayer.lineCap = CAShapeLayerLineCap.butt
           
            layer.addSublayer(strokeLayer)
            
            return strokeLayer
        }()
        strokeLayer!.bounds = layer.bounds
        strokeLayer!.frame = CGRect(x: widthInset+0.32*(layer.frame.width-2*widthInset), y: heightInset+0.42*(layer.frame.height-2*heightInset), width: (1 - 2*0.32)*(layer.frame.width-2*widthInset), height: (1 - 2*0.42)*(layer.frame.height-2*heightInset))
        strokeLayer!.lineWidth = strokeLayer!.frame.height/18
    }
    
    func drawWave() {
        let bezierPath = CGMutablePath()
        var first: Bool = true
        
        tri_waveform = 1.0
        saw_waveform = 1.0
        pwm_waveform = 1.0
        var initial_y: CGFloat = 0.0
        var end_y: CGFloat = 0.0
        for i in stride(from: 0, to: strokeLayer!.frame.width, by: 0.5) {
            if (first) {
                initial_y = strokeLayer!.frame.height*(0.5 + 0.5*CGFloat(osc_tick()))
                bezierPath.move(to: CGPoint(x: i, y: initial_y))
                first = false
            }
            else {
                end_y = strokeLayer!.frame.height*(0.5 + 0.5*CGFloat(osc_tick()))
                bezierPath.addLine(to: CGPoint(x: i, y: end_y))
            }
        }
        //CGPathMoveToPoint(bezierPath, nil, 0.0, initial_y)
        //CGPathAddLineToPoint(bezierPath, nil, 0.0, end_y)
        
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        strokeLayer!.path = bezierPath
        CATransaction.commit()
    }
    
    func tri_tick(_ system_sample_rate: Double, duty: Double, freq: Double)->Double {
        var duty = duty
        duty = max(0.01, duty);
        duty = min(0.99, duty);
        duty = 0.5*(duty + 1.0);
        let P = system_sample_rate/freq;
        let samples_pos = duty*P;
        let samples_neg = (1.0-duty)*P;
        let slope_pos = 1/samples_pos;
        let slope_neg = 1/samples_neg;
        if (tri_waveform < 1.0) {
            tri_waveform += slope_pos;
        }
        else if (tri_waveform < 2.0) {
            tri_waveform += slope_neg;
        }
        else {
            tri_waveform -= 2.0;
        }
        var output: Double;
        if (tri_waveform < 1.0) {
            output = tri_waveform;
        }
        else {
            output = 2.0 - tri_waveform;
        }
        output *= 2.0;
        output -= 1.0;
        return output;
    }
    
    func pwm_tick(_ system_sample_rate: Double, duty: Double, freq: Double)->Double {
        let P = system_sample_rate/freq;
        var output: Double;
        if (pwm_waveform > duty) {
            output = 1.0;
        }
        else {
            output = -1.0;
        }
        pwm_waveform += 1.0/P;
        if (pwm_waveform > 1.0) {
            pwm_waveform -= 1.0;
        }
        return output;
    }
    
    func saw_tick(_ system_sample_rate: Double, freq: Double)->Double {
        if (saw_waveform > 1.0) {
            saw_waveform -= 1.0;
        }
        saw_waveform += freq/system_sample_rate;
        return 2*saw_waveform - 1.0;
    }
    
    func osc_tick()->Double {
        let crossfade_delta = 0.02;
        // Common Elements
        let osc3_wave_filtered = Double(knobValue);
        let osc3_wave = 0.95*osc3_wave_filtered;
        var wave_shape_skewed: Double;
        let middle = 1.0/3.0;
        if (osc3_wave > middle) {
            wave_shape_skewed = (0.5/(1.0 - middle))*(osc3_wave - middle) + 0.5;
        }
        else {
            wave_shape_skewed = (0.5/middle)*osc3_wave;
        }
        // low frequency
        let osc_shared_saw = saw_tick(Double(strokeLayer!.frame.width), freq: 0.5);
    
        var oscillator_tri_thru_mid = 0.0;
        if (osc3_wave < (middle + crossfade_delta)) {
            // Oscillator Waveform: Left Half of Wave Knob
            let osc_duty_tri = max(0.0, min(1.0, 1.0 - 2.0*wave_shape_skewed)); // tri-saw duty
            // low frequency
            let osc_shared_tri = 1.4*sqrt(osc_duty_tri)*tri_tick(Double(strokeLayer!.frame.width), duty: (1-osc_duty_tri), freq: 0.5);
            
            let osc_tri_tri       = 0.62*osc_duty_tri*osc_shared_tri;                          // Traingle wave at half duty cycle
            let osc_tri_saw       = 1.2*(1.0 - osc_duty_tri)*osc_shared_saw;                   // ramp slope increases as waveform transitions from triangle to saw
            let osc_tri_main      = osc_tri_tri + osc_tri_saw;                                 // Triangle and saw ramp
            let osc_tri_pre_gain  = 1.4 - 0.8*abs(osc_duty_tri - 0.5);                         // gain of main elements
            let osc_tri_scaled    = osc_tri_pre_gain*osc_tri_main;                             // scale pre capacitor
            let osc_tri_post_gain = 1.0 - 0.4*(1 - osc_duty_tri);                              // gain after smoothing
            // Tri through Saw Output
            oscillator_tri_thru_mid = osc_tri_post_gain*osc_tri_scaled;
        }
    
        var oscillator_mid_thru_pwm = 0.0;
        if (osc3_wave > (middle - crossfade_delta)) {
            // Oscillator Waveform: Right Half of Wave Knob
            let osc_duty_pwm = max(0.0, min(1.0, (1.0 - wave_shape_skewed)*2.0)); // saw-pwm duty
            // low frequency
            let osc_shared_pwm = 0.55*pwm_tick(Double(strokeLayer!.frame.width), duty: osc_duty_pwm, freq: 0.5);
    
            let osc_pwm_saw         = 0.3*osc_duty_pwm*osc_duty_pwm*osc_shared_saw;              // ramp slope increases as waveform transitions from pwm to saw
            let osc_pwm_pulse_gain  = 0.39 - max(0, osc_duty_pwm - 0.78);		                 // PWM gain
            let osc_pwm_pulse       = osc_pwm_pulse_gain*(osc_shared_pwm + 0.4);                 // PWM pulse
            let osc_pwm_main        = osc_pwm_saw + osc_pwm_pulse;                               // Saw ramp and PWM
            let osc_pwm_pre_gain    = 3.3*(1.0 - 0.3*osc_duty_pwm);                              // gain of main elements
            let osc_pwm_scaled      = osc_pwm_pre_gain*osc_pwm_main;                             // scale pre capacitor
            let osc_pwm_post_gain   = 0.75 + 0.36*osc_duty_pwm;
            let osc_pwm_bias		   = 1.1*osc_duty_pwm - 1.1;
            // Saw through PWM Output
            oscillator_mid_thru_pwm = osc_pwm_post_gain*osc_pwm_scaled + 0.6*osc_pwm_pulse + osc_pwm_bias;
        }
    
        var mix: Double;
        if (osc3_wave > middle) {
            mix = oscillator_mid_thru_pwm;
        }
        else {
            mix = oscillator_tri_thru_mid;
        }
        if (osc3_wave > (middle - crossfade_delta) && osc3_wave < (middle + crossfade_delta)) {
            let cross_fader = (osc3_wave - (middle - crossfade_delta))/(2*crossfade_delta);
            mix = (1-cross_fader)*oscillator_tri_thru_mid + cross_fader*oscillator_mid_thru_pwm;
        }
        return mix;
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
    
    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        super.beginTracking(touch, with: event)
        //print("begin")
        widthInset = frame.size.width/Config.INSET_DIVIDER/4
        heightInset = frame.size.height/Config.INSET_DIVIDER/4
        
        startLocation = touch.location(in: self)
        
        labelDuringTouch(startLocation.y)
        
        CATransaction.begin()
        CATransaction.setValue(true, forKey:kCATransactionDisableActions);
        strokeLayer!.frame = CGRect(x: widthInset+0.32*(layer.frame.width-2*widthInset), y: heightInset+0.42*(layer.frame.height-2*heightInset), width: (1 - 2*0.32)*(layer.frame.width-2*widthInset), height: (1 - 2*0.42)*(layer.frame.height-2*heightInset))
        strokeLayer!.lineWidth = strokeLayer!.frame.height/18
        CATransaction.commit()
        textField?.isHidden = false
        
        self.sendActions(for: UIControl.Event.editingDidBegin)
        
        //Redraw
        setNeedsDisplay()
        
        touched = true
        
        return true
    }
    
    func labelDuringTouch(_ y:CGFloat) {
        //Define the Font
        let font = UIFont(name: "Avenir", size: (frame.size.width-2*widthInset)/Config.FONT_DIVIDER)
        textField?.font = font
        //Calculate font size needed to display 3 numbers
        let str = "0.00" as NSString
        let fontSize = str.size(withAttributes: convertToOptionalNSAttributedStringKeyDictionary([convertFromNSAttributedStringKey(NSAttributedString.Key.font):font!]))
        
        if (y < frame.size.height/2.0 - (frame.size.width-widthInset)/2.5) {
            textField?.frame = CGRect(
                x: widthInset,
                y: (frame.size.height - fontSize.height) / 2.0 + (frame.size.height-2*heightInset)/2.5,
                width: frame.size.width-2*widthInset, height: fontSize.height);
        }
        else {
            textField?.frame = CGRect(
                x: widthInset,
                y: (frame.size.height - fontSize.height) / 2.0 - (frame.size.height-2*heightInset)/2.6,
                width: frame.size.width-2*widthInset, height: fontSize.height);
        }
        
        // Label field
        labelField?.font = font
        labelField?.frame = CGRect(
            x: widthInset,
            y: (frame.size.height - fontSize.height) / 2.0 + (frame.size.height-2*heightInset)/3.5,
            width: frame.size.width-2*widthInset, height: fontSize.height);
    }
    
    override func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        super.continueTracking(touch, with: event)
        //print("continue")
        let location = touch.location(in: self)
        let diff = (location.y - startLocation.y)/self.frame.height/Config.DIFF_DIVIDER;
        knobValue -= Float(diff);
        if (knobValue > 1.0) {
            knobValue = 1.0
        }
        else if (knobValue < 0.0) {
            knobValue = 0.0;
        }
        if (stepped == true) {
            integerValue = integerMin + Int(Float(integerMax-integerMin)*knobValue + 0.5)
        }
        
        labelDuringTouch(location.y)
        
        self.sendActions(for: UIControl.Event.editingChanged)
        
        startLocation = location
        
        //Redraw
        setNeedsDisplay()
        
        return true
    }
    
    override func cancelTracking(with event: UIEvent?) {
        super.cancelTracking(with: event)
        endTouch()
    }
    
    override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        super.endTracking(touch, with: event)
        endTouch()
    }
    
    func endTouch() {
        //print("end")
        widthInset = frame.size.width/Config.INSET_DIVIDER
        heightInset = frame.size.height/Config.INSET_DIVIDER
        
        //Define the Font
        let font = UIFont(name: "Avenir", size: (frame.size.width-2*widthInset)/Config.FONT_DIVIDER)
        textField?.font = font
        //Calculate font size needed to display 3 numbers
        let str = "0.00" as NSString
        let fontSize = str.size(withAttributes: convertToOptionalNSAttributedStringKeyDictionary([convertFromNSAttributedStringKey(NSAttributedString.Key.font):font!]))
        
        textField?.frame = CGRect(
            x: widthInset,
            y: (frame.size.height - fontSize.height) / 2.0,
            width: frame.size.width-2*widthInset, height: fontSize.height);
        
        // Label field
        labelField?.font = font
        labelField?.frame = CGRect(
            x: widthInset,
            y: (frame.size.height - fontSize.height) / 2.0 + (frame.size.height-2*heightInset)/3.5,
            width: frame.size.width-2*widthInset, height: fontSize.height);
        
        CATransaction.begin()
        CATransaction.setValue(true, forKey:kCATransactionDisableActions);
        strokeLayer!.frame = CGRect(x: widthInset+0.32*(layer.frame.width-2*widthInset), y: heightInset+0.42*(layer.frame.height-2*heightInset), width: (1 - 2*0.32)*(layer.frame.width-2*widthInset), height: (1 - 2*0.42)*(layer.frame.height-2*heightInset))
        strokeLayer!.lineWidth = strokeLayer!.frame.height/18
        CATransaction.commit()
        
        if (displayWaveform) {
            textField?.isHidden = true
        }
        
        self.sendActions(for: UIControl.Event.editingDidEnd)
        
        //Redraw
        setNeedsDisplay()
        
        touched = false
        
        if (stepped == true) {
            knobValue = Float(integerValue-integerMin)/Float(integerMax-integerMin)
        }
    }
    
    //Use the draw rect to draw the Background, the Circle and the Handle
    override func draw(_ rect: CGRect){
        super.draw(rect)
        
        if (displayWaveform) {
            drawWave()
        }
        
        //Update the textfield
        if (touched && !stepped) {
            textField?.text = "\(displayText) \(unitsText)"
        }
        else {
            textField?.text = "\(displayText)"
        }
        
        let radius = (self.frame.size.width-2*widthInset)/2 - (self.frame.size.width-2*widthInset)/Config.RADIUS_DIVIDER
        
        let ctx = UIGraphicsGetCurrentContext()
        
        
        /** Draw the Background **/
        
        ctx?.addArc(center: CGPoint(x: self.frame.size.width/2.0, y: self.frame.size.height / 2.0), radius: radius, startAngle: CGFloat(Config.BOTTOM_MULT*2*Double.pi + Double.pi/2), endAngle: CGFloat((1.0 - Config.BOTTOM_MULT)*2*Double.pi + Double.pi/2), clockwise: false)
        UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0).set()
        
        ctx?.setLineWidth((frame.size.width-2*widthInset)/Config.BACKGROUND_DIVIDER)
        ctx?.setLineCap(CGLineCap.butt)
        
        ctx?.drawPath(using: CGPathDrawingMode.stroke)
        
        
        /** Draw the circle **/
        if (zeroCenter) {
            if (knobValue < 0.5) {
                ctx?.addArc(center: CGPoint(x: self.frame.size.width/2, y: self.frame.size.height/2), radius: radius, startAngle: CGFloat((1.08*Config.BOTTOM_MULT + (1.0 - 2*1.08*Config.BOTTOM_MULT)*Double(knobValue))*2*Double.pi + Double.pi/2), endAngle: CGFloat(3*Double.pi/2), clockwise: false)
                let myColor = color.withAlphaComponent(0.5 + 0.5*CGFloat(2*(0.5-knobValue)))
                myColor.set()
            }
            else {
                ctx?.addArc(center: CGPoint(x: self.frame.size.width/2, y: self.frame.size.height/2), radius: radius, startAngle: CGFloat(3*Double.pi/2), endAngle: CGFloat((1.08*Config.BOTTOM_MULT + (1.0 - 2*1.08*Config.BOTTOM_MULT)*Double(knobValue))*2*Double.pi + Double.pi/2), clockwise: false)
                let myColor = color.withAlphaComponent(0.5 + 0.5*CGFloat(2*(knobValue-0.5)))
                myColor.set()
            }
        }
        else {
            if (stepped == true) {
                let myKnobValue = Double(integerValue-integerMin)/Double(integerMax-integerMin)
                let startAngle = CGFloat(1.08*Config.BOTTOM_MULT*2*Double.pi + Double.pi/2)
                let endAngle = CGFloat((1.08*Config.BOTTOM_MULT + (1.0 - 2*1.08*Config.BOTTOM_MULT)*myKnobValue)*2*Double.pi + Double.pi/2)
                ctx?.addArc(center: CGPoint(x: self.frame.size.width/2, y: self.frame.size.height/2), radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
                let myColor = color.withAlphaComponent(0.5 + 0.5*CGFloat(myKnobValue))
                myColor.set()
            }
            else {
                ctx?.addArc(center: CGPoint(x: self.frame.size.width/2, y: self.frame.size.height/2), radius: radius, startAngle: CGFloat(1.08*Config.BOTTOM_MULT*2*Double.pi + Double.pi/2), endAngle: CGFloat((1.08*Config.BOTTOM_MULT + (1.0 - 2*1.08*Config.BOTTOM_MULT)*Double(knobValue))*2*Double.pi + Double.pi/2), clockwise: false)
                let myColor = color.withAlphaComponent(0.5 + 0.5*CGFloat(knobValue))
                myColor.set()
            }
        }
        
        
        ctx?.setLineWidth((frame.size.width-2*widthInset)/Config.FOREGROUND_DIVIDER)
        ctx?.setLineCap(CGLineCap.butt)
        
        ctx?.drawPath(using: CGPathDrawingMode.stroke)
        
        /* Draw the handle */
        drawTheHandle(ctx!)

    }
    
    /** Draw a white knob over the circle **/
    
    func drawTheHandle(_ ctx:CGContext){
        
        ctx.saveGState();
        
        //I Love shadows
        ctx.setShadow(offset: CGSize(width: 0, height: 0), blur: 3, color: UIColor.black.cgColor);
        
        //Get the handle position
        var handleCenter = CGPoint(x: 0, y: 0)
        
        if (stepped == true) {
            handleCenter = pointFromAngle((1.08*Config.BOTTOM_MULT + (1.0 - 2*1.08*Config.BOTTOM_MULT)*Double(integerValue-integerMin)/Double(integerMax-integerMin))*2*Double.pi + Double.pi/2)
        }
        else {
            handleCenter = pointFromAngle((1.08*Config.BOTTOM_MULT + (1.0 - 2*1.08*Config.BOTTOM_MULT)*Double(knobValue))*2*Double.pi + Double.pi/2)
        }

        //Draw It!
        UIColor(white:1.0, alpha:0.7).set();
        ctx.fillEllipse(in: CGRect(x: handleCenter.x, y: handleCenter.y, width: (frame.size.width-2*widthInset)/Config.FOREGROUND_DIVIDER, height: (frame.size.width-2*widthInset)/Config.FOREGROUND_DIVIDER));
        
        ctx.restoreGState();
    }
    
    /** Given the angle, get the point position on circumference **/
    func pointFromAngle(_ angle:Double)->CGPoint{
        
        let radius = (frame.size.width-2*widthInset)/2 - (frame.size.width-2*widthInset)/Config.RADIUS_DIVIDER
    
        //Circle center
        let centerPoint = CGPoint(x: self.frame.size.width/2.0 - (frame.size.width-2*widthInset)/Config.FOREGROUND_DIVIDER/2.0, y: self.frame.size.height/2.0 - (frame.size.width-2*widthInset)/Config.FOREGROUND_DIVIDER/2.0);

        //The point position on the circumference
        var result:CGPoint = CGPoint.zero
        let y = round(Double(radius) * sin(angle)) + Double(centerPoint.y)
        let x = round(Double(radius) * cos(angle)) + Double(centerPoint.x)
        result.y = CGFloat(y)
        result.x = CGFloat(x)
            
        return result;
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
