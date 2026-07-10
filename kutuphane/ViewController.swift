//
//  ViewController.swift
//  kutuphane
//
//  Created by ahmet furkan arslan on 9.07.2026.
//

import UIKit
struct Kitap: Decodable {  //   decodable çünkü json u parse edip bu yapıya dönüştürecek. tam tersi için  encodable falan vardı sanırım ona bi bak
        let title: String
        let author_name: [String]?   // birden fazla yazar oalbiliyor.
        let first_publish_year: Int?
    let cover_i: Int?
    }

struct AramaSonucu: Decodable {
    let docs: [Kitap]
}

class ViewController: UIViewController,UISearchBarDelegate,  UITableViewDataSource, UITableViewDelegate ,  KitapDetayDelegate{     // viewcontroller ismini kitaparamasayfası yap

    let myBar = UISearchBar()
    let myTable = UITableView()
    var kitaplar: [Kitap] = []
    var favoriler: [Kitap] = []
    var favorilerSayfasi: FavorilerViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.yellow   // table ekranı kapladığı için ekran artık sarı değil
        myBar.delegate = self                  // butonu kullandığımda delegate e ihtiyacım var. bu yüzden bu sayfanın kendisini delagate yapıyorum
        navigationItem.titleView = myBar        // navigation barında normalde başlık olurdu onun yerine myBar ı koyduk
        myTable.dataSource = self                  // tabloya veriyi buradan sağlayacağız UITableViewDataSourcefonksiyonlarını kullanmak için
        myTable.delegate = self                      // tabloda bir satıra girmek için
        view.addSubview(myTable)                    // tabloyu ekrana koymak için
        myTable.frame = view.bounds                 // ekranin sınıtlarına göre tabloyu yerleştirdik
    }
    
    func searchBarSearchButtonClicked(_ whichBar: UISearchBar) {
        guard let aramaKelimesi = whichBar.text, !aramaKelimesi.isEmpty else { return }  // guard koşulu sağlayanı içeri alıyor.yani nilse ya da "" boşsa
        
//        guard şart1, şart2, şart3 else { return }
//        Hepsi sağlanmalı. Biri bile sağlanmazsa else çalışır.
        
        print(aramaKelimesi)
        let url = URL(string: "https://openlibrary.org/search.json?q=\(aramaKelimesi)")
        // url burada nil olabilir çünkü kütüphanede URL? ile  tanımlanmış ama günün sonunda  nil olmaması lazım
        
        guard let doluUrl = url else { return }
        // buradan sonra nil olmadığına eminiz.
        
        URLSession.shared.dataTask(with: doluUrl)
        {
            veri, yanit, hata in
            if let varsaHata = hata
            {
                print("Hata: \(varsaHata)")
                return
            }
            
            guard let doluVeri = veri else
            {
                return
            }  // gelen veri nilse biter, değilse devam
            
            do      // json u aramasonucu türüne çevirir başarısız zolursa catch çalışır 
            {
                let sonuc = try JSONDecoder().decode(AramaSonucu.self, from: doluVeri)
                DispatchQueue.main.async
                {
                    self.kitaplar = sonuc.docs
                    self.myTable.reloadData()
                }
                
                // burası main threadde olması gerektiği için bunu yaptık. çünkü tablo yenilenecek. aslında ilk satırı dışarıda da yapabilirdik ama ilk satır dışarda daha geç biterse tablo yenilenirken sorun olabilir 
            }
            catch
            {
                print("JSON hatası: \(error)")
            }
        }
        .resume()  // resume yazmazsak istek atmıyor. başlaması için
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return kitaplar.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "cell")
        let kitap = kitaplar[indexPath.row]
        cell.textLabel?.text = kitap.title
        cell.detailTextLabel?.text = kitap.author_name?.first ?? "Yazar bilinmiyor"
        if let coverId = kitap.cover_i {
            let resimUrl = URL(string: "https://covers.openlibrary.org/b/id/\(coverId)-S.jpg")!
            URLSession.shared.dataTask(with: resimUrl) { veri, _, _ in
                if let veri = veri, let resim = UIImage(data: veri) {
                    DispatchQueue.main.async {
                        cell.imageView?.image = resim
                        cell.setNeedsLayout()
                    }
                }
            }.resume()
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let seciliKitap = kitaplar[indexPath.row]
        let detayEkrani = kitapDetay()
        detayEkrani.kitap = seciliKitap
        detayEkrani.delegate = self                 // detay ekranının delegesi burası.
        navigationController?.pushViewController(detayEkrani, animated: true)
    }
    func favoriyeEkle(kitap: Kitap) {       // favori olarak eklenen kitabı "FavorilerViewController" türündeki sayfanın "var favoriler: [Kitap] = []" değişkenine ekledik.
        favoriler.append(kitap)
        favorilerSayfasi?.favoriler = favoriler
    }
}

