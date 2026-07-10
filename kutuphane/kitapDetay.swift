import UIKit

protocol KitapDetayDelegate: AnyObject {  // anyobject sadece classların protocole uymasını sağlıyor
    func favoriyeEkle(kitap: Kitap)
}

class kitapDetay: UIViewController
{
    var kitap: Kitap?                       // başlangıçta boş olabilir
    weak var delegate: KitapDetayDelegate?      // retain cycle olmasın diye. kitap detayın delegate i viewcontroller. ama view controller da burayı tutuyor. retain cycle oluyor. bu sebeple bağı weak yaptık
    override func viewDidLoad()
    {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        guard let kitap = kitap else { return }
        title = kitap.title                     // kitap nil değilse başlığa adını yaz
        
        let baslikLabel = UILabel()
        baslikLabel.text = kitap.title
        baslikLabel.numberOfLines = 0
        baslikLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        baslikLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(baslikLabel)

        let yazarLabel = UILabel()
        yazarLabel.text = kitap.author_name?.first ?? "Yazar bilinmiyor"
        yazarLabel.font = UIFont.systemFont(ofSize: 16)
        yazarLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(yazarLabel)
        
        let resimView = UIImageView()
        resimView.contentMode = .scaleAspectFit
        resimView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(resimView)

        if let coverId = kitap.cover_i {
            let resimUrl = URL(string: "https://covers.openlibrary.org/b/id/\(coverId)-M.jpg")!
            URLSession.shared.dataTask(with: resimUrl) { veri, _, _ in
                if let veri = veri, let resim = UIImage(data: veri) {
                    DispatchQueue.main.async {
                        resimView.image = resim
                    }
                }
            }.resume()
        }
        
        let yilLabel = UILabel()
        yilLabel.text = kitap.first_publish_year.map { "Yayın yılı: \($0)" } ?? "Yıl bilinmiyor"
        yilLabel.font = UIFont.systemFont(ofSize: 14)
        yilLabel.textColor = .gray
        yilLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(yilLabel)

        let favoriButon = UIButton(type: .system)
        favoriButon.setTitle("Favorilere Ekle", for: .normal)
        favoriButon.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(favoriButon)
        favoriButon.addTarget(self, action: #selector(favoriyeEkle), for: .touchUpInside)       // butona bastığımızda ne olacağını (favoriyeEkle) kendimiz yazdığımız için elle bağladık.
        
        
        NSLayoutConstraint.activate([
            resimView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            resimView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            resimView.widthAnchor.constraint(equalToConstant: 120),
            resimView.heightAnchor.constraint(equalToConstant: 180),
            
            baslikLabel.topAnchor.constraint(equalTo: resimView.bottomAnchor, constant: 16),
            baslikLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            baslikLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            yazarLabel.topAnchor.constraint(equalTo: baslikLabel.bottomAnchor, constant: 8),
            yazarLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            
            yilLabel.topAnchor.constraint(equalTo: yazarLabel.bottomAnchor, constant: 8),
            yilLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            
            favoriButon.topAnchor.constraint(equalTo: yilLabel.bottomAnchor, constant: 24),
            favoriButon.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16)
        ])
    }
    @objc func favoriyeEkle() {
        guard let kitap = kitap else { return }
        delegate?.favoriyeEkle(kitap: kitap)
    }

}
