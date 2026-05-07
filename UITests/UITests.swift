import XCTest

final class UITests: XCTestCase {
    
    let app = XCUIApplication()
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        app.launch()
    }
    
    // MARK: - 1. ADIM: BAŞARILI POST EKLEME VE LİSTEDE GÖRME
    func test_1_CreatePostAndVerifyOnList() throws {
        let addPostButton = app.buttons["btn_add_post"]
        XCTAssertTrue(addPostButton.waitForExistence(timeout: 2.0), "Post Ekle butonu bulunamadı")
        addPostButton.tap()
        
        // Alanları doldur
        let titleField = app.textFields["txt_title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2.0))
        titleField.tap()
        titleField.typeText("Yeni Test Başlığı")
        
        let bodyField = app.textFields["txt_body"]
        bodyField.tap()
        bodyField.typeText("Bu bir test içeriğidir.")
        
        // Klavyeyi kapat ve gönder
        app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.05)).tap()
        app.buttons["btn_submit"].tap()
        
        // Sheet kapanıp ana ekrana dönmesini ve postun LİSTEDE görünmesini bekle
        let addedPostTitle = app.staticTexts["Yeni Test Başlığı"]
        XCTAssertTrue(addedPostTitle.waitForExistence(timeout: 4.0), "Eklenen post ana listede görünmedi!")
        
        // Yanındaki "Yerel" etiketini de doğrula (Slayt 8 - Accessibility Identifier yok ama text araması yapabiliriz)
        let localTag = app.staticTexts["Yerel"]
        XCTAssertTrue(localTag.waitForExistence(timeout: 2.0), "Yerel etiketi görünmedi!")
        
        // İZLEYİCİ/MÜLKATÇI GÖRSÜN DİYE 2 SANİYE BEKLE
        sleep(2)
    }
    
    // MARK: - 2. ADIM: EKLENEN POSTU KAYDIRARAK SİLME
    func test_2_DeleteLocalPost() throws {
        // Silinecek postu listede bul (Önceki testten kalma olmalı)
        let postToDelete = app.staticTexts["Yeni Test Başlığı"]
        XCTAssertTrue(postToDelete.waitForExistence(timeout: 2.0), "Silinecek post bulunamadı!")
        
        // Listedeki ilk hücreyi bul ve sola kaydır (Swipe to delete)
        let firstCell = app.cells.firstMatch
        if firstCell.exists {
            firstCell.swipeLeft()
            
            // Simülatör dili Türkçe veya İngilizce olabilir, ikisine de uyumlu yazıyoruz
            let deleteButtonEN = app.buttons["Delete"]
            let deleteButtonTR = app.buttons["Sil"]
            
            if deleteButtonEN.waitForExistence(timeout: 2.0) {
                deleteButtonEN.tap()
            } else if deleteButtonTR.waitForExistence(timeout: 1.0) {
                deleteButtonTR.tap()
            } else {
                XCTFail("Silme butonuna erişilemedi")
            }
            
            // Silindikten sonra postun artık EKRANDA OLMAMASI lazım (Negatif Assertions)
            // waitForExistence false dönmeli veya exists false olmalı
            let doesNotExist = !postToDelete.exists
            XCTAssertTrue(doesNotExist, "Post silinemedi, hala listede duruyor!")
            
            // İZLEYİCİ/MÜLKATÇI GÖRSÜN DİYE 2 SANİYE BEKLE
            sleep(2)
        }
    }
    
    // MARK: - 3. ADIM: BOŞ POST GÖNDEREREK HATA ALMA
    func test_3_EmptyPostShowsError() throws {
        let addPostButton = app.buttons["btn_add_post"]
        XCTAssertTrue(addPostButton.waitForExistence(timeout: 2.0), "Post Ekle butonu bulunamadı")
        addPostButton.tap()
        
        let submitButton = app.buttons["btn_submit"]
        XCTAssertTrue(submitButton.waitForExistence(timeout: 2.0))
        
        // ALANLARI DOLDURMADAN DİREKT GÖNDER'E BAS
        submitButton.tap()
        
        // HATA MESAJINI DOĞRULA
        let errorMessage = app.staticTexts["lbl_form_error"]
        XCTAssertTrue(errorMessage.waitForExistence(timeout: 2.0), "Boş alan uyarısı görünmeliydi!")
        
        // İçeriğini de kontrol et
        XCTAssertTrue(errorMessage.label.contains("boş bırakılamaz"))
    }
}
