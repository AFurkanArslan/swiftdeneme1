import UIKit

class FavorilerViewController: UIViewController, UITableViewDataSource {
    
    var favoriler: [Kitap] = []
    let myTable = UITableView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        title = "Favoriler"
        myTable.dataSource = self
        myTable.frame = view.bounds
        view.addSubview(myTable)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        myTable.reloadData()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return favoriler.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        cell.textLabel?.text = favoriler[indexPath.row].title
        return cell
    }
}
