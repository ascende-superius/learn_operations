import UIKit

@objc protocol LoginViewControllerDelegate {
    func loginViewControllerDidLogin(loginViewController: LoginViewController)
}

class LoginViewController : UITableViewController, UITextFieldDelegate {
    @IBOutlet var emailTextField: UITextField!
    @IBOutlet var passwordTextField: UITextField!
    
    var delegate: LoginViewControllerDelegate?
    var activityIndicator: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        activityIndicator = UIActivityIndicatorView(style: .medium)
        activityIndicator.hidesWhenStopped = true
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: activityIndicator)
    }
    
    @IBAction func submit(button: UIBarButtonItem!) {
        button.isEnabled = false
        activityIndicator.startAnimating()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(100)) {
            self.activityIndicator.stopAnimating()
            button.isEnabled = true
            
            if ((self.emailTextField.text ?? "").isEmpty == false) && self.passwordTextField.text == "password" {
                self.loginSuccess()
            } else {
                self.loginFailure()
            }
        }
    }
    
    func loginSuccess() {
        AuthStore.instance.login(authToken: "asdf123")
        delegate?.loginViewControllerDidLogin(loginViewController: self)
        dismiss(animated: true, completion: nil)
    }
    
    func loginFailure() {
        let alert = UIAlertController(title: "Invalid Login", message: "Please check your credentials and try again", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    internal func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === emailTextField {
            passwordTextField.becomeFirstResponder()
        } else {
            passwordTextField.resignFirstResponder()
            submit(button: navigationItem.rightBarButtonItem)
        }
        return false
    }
}
