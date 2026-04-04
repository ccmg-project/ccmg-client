import { UserModel, Course } from "../types/models";

import banner1 from "@/assets/images/banner1.jpg";
import banner6 from "@/assets/images/banner6.jpg";
import banner7 from "@/assets/images/banner7.jpg";

const ALTOPICS = [
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774753864/C%C4%90_1_hhgrgk_lbus6q.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754052/CD2_wfcjlq_ixguou.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774753864/CD3_yc0wye_lyswuq.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774753864/C%C4%90_1_hhgrgk_lbus6q.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774753864/CD5_slnd0c_ssvkcc.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774753901/CD6_zzrr9g_a8byip.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754045/CD7_rxtzep_agqow7.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754046/CD8_gxgnrm_wymjk6.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754046/CD9_kslyqt_s2gp62.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754054/CD10_msnble_wfjj2l.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754054/CD11_n2vepp_rwyrbj.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754055/CD12_rebrbv_rfl4nu.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754055/CD13_zpim5x_ihsx1i.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754056/CD14_mzl4q5_egxwoo.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754056/CD14_mzl4q5_egxwoo.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_400/v1774754055/CD16_lskewq_iof66v.png",
];

export const BANNERIMAGES = [
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_800/v1774754051/banner2_g3qufr_oikrng.jpg",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_800/v1774754047/Hoithao_VARS_Photobooth_v3_fzh7pt_m8k78e.jpg",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_800/v1774754050/5f4c3f41-eb5e-42fa-9ecd-76e2301ae150_ytyo1o_vy3jad.png",
  "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_800/v1774754051/banner3_csmcnm_qku8cb.jpg",
  banner1,
  banner6,
  banner7,
];

export const mockBanners = BANNERIMAGES.map((img, index) => ({
  id: index + 1,
  imageUrl: img,
  title: `Banner ${index + 1}`,
}));

export const mockUser: UserModel = {
  uid: "user_12345",
  zaloId: "zalo_12345",
  userName: "Nguyen Van A",
  email: "nguyenvana@example.com",
  bod: new Date("1995-05-15"),
  gender: "Male",
};

export const mockCourses: Course[] = [
  // ===== AutomationLand Specialties =====
  ...([
    "Chuyên đề 1: Các quy định pháp luật về kinh doanh bất động sản",
    "Chuyên đề 2: Các quy định pháp luật về nhà ở liên quan đến kinh doanh bất động sản",
    "Chuyên đề 3: Các quy định pháp luật về đất đai liên quan đến kinh doanh bất động sản",
    "Chuyên đề 4: Các quy định pháp luật về đầu tư liên quan đến kinh doanh bất động sản",
    "Chuyên đề 5: Các quy định pháp luật về dân sự liên quan đến kinh doanh bất động sản",
    "Chuyên đề 6: Các quy định pháp luật về công chứng liên quan đến kinh doanh bất động sản",
    "Chuyên đề 7: Các quy định pháp luật về doanh nghiệp liên quan đến kinh doanh bất động sản",
    "Chuyên đề 8: Các quy định pháp luật về thuế, phí, lệ phí liên quan đến kinh doanh bất động sản",
    "Chuyên đề 9: Các quy định pháp luật về phòng chống rửa tiền liên quan đến kinh doanh bất động sản",
    "Chuyên đề 10: Các quy định pháp luật về xử lý vi phạm hành chính liên quan đến kinh doanh bất động sản",
    "Chuyên đề 11: Tổng quan chung về thị trường bất động sản",
    "Chuyên đề 12: Nguyên lý hình giá bất động sản và tư vấn giá bất động sản",
    "Chuyên đề 13: Tổng quan về dịch vụ môi giới bất động sản",
    "Chuyên đề 14: Quy trình và kỹ năng môi giới bất động sản",
    "Chuyên đề 15: Tổ chức điều hành sàn giao dịch bất động sản",
    "Chuyên đề 16: Quy trình và kỹ năng điều hành sàn giao dịch bất động sản",
  ].map((title, i) => ({
    source: "AutomationLand",
    category: "Chuyên đề đào tạo",
    title: title,
    price: "FREE",
    level: "Cơ bản",
    learningMode: "Online",
    language: "Vietnamese",
    thumbnail: ALTOPICS[i] || ALTOPICS[ALTOPICS.length - 1], // Xử lý nếu dư mảng so với số ảnh
    // link: "https://ccmg.automationland.vn/",
  })) as Course[]),

  // ===== GRESA =====
  {
    source: "GRESA",
    // category: "Tổng Quan Bất Động Sản",
    title: "KHOÁ HỌC CHỨNG CHỈ MÔI GIỚI",
    price: "Liên Hệ",
    level: "Nâng cao",
    // lessons: 4,
    learningMode: "Online",
    language: "Vietnamese",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/v1774754047/KHO%C3%81_H%E1%BB%8CC_CH%E1%BB%A8NG_CH%E1%BB%88_M%C3%94I_GI%E1%BB%9AI_omoeey_lvgmpq.png",
  },
  {
    source: "GRESA",
    // category: "Tổng Quan Bất Động Sản",
    title: "KHOÁ HỌC MÔI GIỚI DỰ ÁN",
    price: "Liên Hệ",
    level: "Nâng cao",
    // lessons: 3,
    learningMode: "Online",
    language: "Vietnamese",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/v1774754050/KHO%C3%81_H%E1%BB%8CC_M%C3%94I_GI%E1%BB%9AI_D%E1%BB%B0_%C3%81N_nzyjwd_nu9hht.png",
  },
  {
    source: "GRESA",
    // category: "Sale & Marketing BĐS",
    title: "KHOÁ HỌC MÔI GIỚI KIỀU BÀO",
    price: "Liên Hệ",
    level: "Cơ bản",
    // lessons: 1,
    learningMode: "Online",
    language: "Vietnamese",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/v1774754050/KHO%C3%81_H%E1%BB%8CC_M%C3%94I_GI%E1%BB%9AI_KI%E1%BB%80U_B%C3%80O_1_z0egjc_rd19qu.png",
  },
  {
    source: "GRESA",
    // category: "Kiến Thức Cơ Bản",
    title: "KHOÁ HỌC MARKETING BĐS",
    price: "Liên Hệ",
    level: "Cơ bản",
    // lessons: 45,
    learningMode: "Online",
    language: "Vietnamese",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/v1774753862/KHO%C3%81_H%E1%BB%8CC_M%C3%94I_GI%E1%BB%9AI_KI%E1%BB%80U_B%C3%80O_2_iath40_xqlzqd.png",
  },
  {
    source: "GRESA",
    // category: "Kiến Thức Cơ Bản",
    title: "KHOÁ HỌC MÔI GIỚI NHÀ PHỐ",
    price: "Liên Hệ",
    level: "Cơ bản",
    // lessons: 45,
    learningMode: "Online",
    language: "Vietnamese",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/v1774753861/KHO%C3%81_H%E1%BB%8CC_M%C3%94I_GI%E1%BB%9AI_NH%C3%80_PH%E1%BB%90_assjpe_kintbn.png",
  },
  {
    source: "GRESA",
    // category: "Kiến Thức Cơ Bản",
    title: "KHOÁ HỌC MÔI GIỚI QUỐC TẾ",
    price: "Liên Hệ",
    level: "Cơ bản",
    // lessons: 45,
    learningMode: "Online",
    language: "Vietnamese",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_600/v1774753861/KHO%C3%81_H%E1%BB%8CC_M%C3%94I_GI%E1%BB%9AI_QU%E1%BB%90C_T%E1%BA%BE_wyohpv_qkphgt.jpg",
  },
  {
    source: "GRESA",
    // category: "Kiến Thức Cơ Bản",
    title: "KHOÁ HỌC QUẢN LÝ SÀN",
    price: "Liên Hệ",
    level: "Cơ bản",
    // lessons: 45,
    learningMode: "Online",
    language: "Vietnamese",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_600/v1774753862/KHO%C3%81_H%E1%BB%8CC_QU%E1%BA%A2N_L%C3%9D_S%C3%80N_cqnvsy_qakpmh.png",
  },
  {
    source: "GRESA",
    // category: "Kiến Thức Cơ Bản",
    title: "ỨNG DỤNG AI VÀO BDS",
    price: "Liên Hệ",
    level: "Cơ bản",
    // lessons: 45,
    learningMode: "Online",
    language: "Vietnamese",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_600/v1774753863/%E1%BB%A8NG_D%E1%BB%A4NG_AI_V%C3%80O_BDS_b747yt_kvcgqy.png",
  },

  // ===== TREBS =====
  {
    source: "TREBS",
    // category: "Valuation & Investment",
    title:
      "FREE Online Seminar: Feng Shui & Vastu Shastra and Their Impact on Real Estate Value",
    price: "FREE",
    level: "Professional",
    lessons: null,
    // learningMode: "Hybrid",
    language: "English",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_600/v1774754046/Feng_Shui_Vastu_Shastra_and_Their_Impact_on_Real_Estate_Value_roeiha_pgrb2s.jpg",
    // link: "https://www.trebs.ac.th/e/271",
  },
  {
    source: "TREBS",
    // category: "Sales & Brokerage",
    title: "Property Trend & Legal Guide in Phuket 2026",
    price: "1,290 Baht/Per",
    level: "Professional",
    lessons: null,
    // learningMode: "Offline",
    language: "Thai",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_600/v1774753862/Property_Trend_Legal_Guide_in_Phuket_2026_vos71i_bnujcl.jpg",
    // link: "https://www.trebs.ac.th/e/259",
  },
  {
    source: "TREBS",
    // category: "Seminar",
    title: "Property Trend & Legal Guide in Pattaya 2026",
    price: "990 Baht/Per",
    level: "Seminar",
    lessons: null,
    // learningMode: "Offline",
    language: "Thai",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_600/v1774753862/Property_Trend_Legal_Guide_in_Pattaya_2026_luvkid_xl5kky.jpg",
    // link: "https://www.trebs.ac.th/e/262",
  },
  {
    source: "TREBS",
    // category: "Developer Training",
    title: "Property Trend & Legal Guide in Chiang Mai 2026",
    price: "990 Baht/Per",
    level: "Professional",
    lessons: null,
    // learningMode: "Offline",
    language: "Thai",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_600/v1774753862/Property_Trend_Legal_Guide_in_Chiang_Mai_2026_bptlbw_xhd8zc.jpg",
    // link: "https://www.trebs.ac.th/e/263",
  },
  {
    source: "TREBS",
    // category: "Developer Training",
    title: "Property Trend & Legal Guide in Khon Kaen 2026",
    price: "990 Baht/Per",
    level: "Professional",
    lessons: null,
    // learningMode: "Offline",
    language: "Thai",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_600/v1774753862/Property_Trend_Legal_Guide_in_Khon_Kaen_2026_wmoges_tphjno.jpg",
    // link: "https://www.trebs.ac.th/e/264",
  },
  {
    source: "TREBS",
    // category: "Developer Training",
    title: "Property Trend & Legal Guide in Bangkok 2026",
    price: "990 Baht/Per",
    level: "Professional",
    lessons: null,
    // learningMode: "Offline",
    language: "Thai",
    thumbnail:
      "https://res.cloudinary.com/dy8znt0yy/image/upload/q_auto,f_auto,w_600/v1774753861/Property_Trend_Legal_Guide_in_Bangkok_2026_peofqg_i4u3cy.jpg",
    // link: "https://www.trebs.ac.th/e/265",
  },
];
