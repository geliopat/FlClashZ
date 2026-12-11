import 'dart:typed_data';

import 'package:fl_clash/common/speedtest_token.dart';
import 'package:flutter_test/flutter_test.dart';

// Cross-check vectors produced by the server-side vendored AES-256-GCM
// seal (aes_gcm.py, cross-verified against Python cryptography 51.x).
// The wire layout is base64url of nonce(12) || ciphertext || tag(16);
// these tests open every vector with package:cryptography and compare
// against the plaintext recorded at generation time.

const _vectorKeyHex =
    '000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f';

const _wireEmpty = 'AAAAAAAAAAAAAAAA8F12rkq5n-Wm9psxSMI2PQ';

const _wireOne = 'AQEBAQEBAQEBAQEBD6Jcp-8rEoeGyT6wl6CYowo';

const _wireToken =
    'AgICAgICAgICAgIC_Us0z9ayVDXm9c6ZUByyfHCNyh65IhmdNzv8M0ZZevblzu9aJjzVwFq4lwsu31beHZBhYq4';

const _wireFourK =
    'AwMDAwMDAwMDAwMDrwp9l0rTE1efHEc_jOsVRlsXt7GbuX3ww_wHXEVj6BPaQn2f5MY2pAnqBU8qCnxbspc27erjB-t_vA1Qxq69GwaLxekVn2XDEYoFDokZBSXvlfDBG80C_E8yeTBij36n_qb44-rmhsJMAkVq1aOEyjK2pXSV4MGo8TxzXrhmPJaSWLe6LAOUyAM4kplDKEG8H7TO4VHSmyCVB02JaB5_rSeDOskfhkaGd9ZkWNEqjeFSYPSd1HqbJlIOW5XdMKB8ICY9_6OU-MKwmAIqotvldri2KjY9gxqBZLjEH4Cgy5_8Hq7p-p0fMXQ7P0K2kcOjtUF9BlIZmaL_E7ErODZUm7AvYaVnBPPKzliPRnmGDHUF74CGmitV8l3dXIwFfeO89vrUZUJ-5YQeW_GrFRoVw4VmM_yNPjHho70GRZuK8H26JOqTyuWZWDmh9o5swuC1Owwu8u37hCJ6bwjI_gZ9Nw9PPu48NYLqE45CJ3svvkMNEXH1wN3aRK1Xj-Skr-SS7pVO3U9q08991vghJObcVf_WJ2a7yTdlRlElmMfEmTqm8BTEUUPBt7UZe1c2ssS_D6LsAP_G7zD9C6oA9Gcaf4bVtEKLHsNgbbM92HNdD5D4atEwuiyLtGygnNxZchQZM7GjNMYp-fRfA-VU_sepuQl-_htPKe3JRUeNA4ueYqSx96kHovAhL6tkWUAal0ROCBezikLgj_jYOjwniYFnryMorc3NXrjsvcCMTewfd8s6xqO1Q282graw_Xxzct1GcwcpHb1grd7RmDRz8HHTMetAZ8Bk33XtBEqrZISgL6zKf8KApTU3sGhCazAeKlhR2a49nBfy3y0dKH2mp_uv1S5E3WkeeP5Ajnmu7ksKiELi3Vx7GF1VAUNYtFeN4_hDHlzwoesSraS9whO-d3yfg6LuJhF_yNfDaknvMzpowYtU-QS7LOt-Z-sn5pCsuzmXn6XXQI8Fdftf7Jpp32z7I3aEFPA8QKwSu-0-z17c7yRapAMlottaMMAHy5hwJZRgFYizNKK0p1tu136aNM5KraCOHBEW12oG-XHN2v8A59WpvuzwdqQg6IO-dUMwyOQ7kykN_X7lNtUkeT9tEYR_XxJ2QFfSxd7ZtBaDnveTloaYjzoSD8O1Bv63HDGjDPEnhSNln-GlyX8J-r8mohkzwLmSzTpfovDHFICdW4SYurwZd7pn71snm8ymI_yL88YUhs34-sigAgciF1r0IW6E1TCz-p3jbgPPJjIXztbZAtnYM0JRjUIWJFl8ZLcoivYsb_S_tvyRzsSDi_59xFJ4OsNfHOaL7zrbB7UN9yVgtG6HBJWemcwrCJjuPhltmyp7qu9mAXrsWW6yFPwq46xMiN2EO-r5Zhyv1giZFc1_tICKt---5SWYmeIOYgqp-Uv0jCckB81-AjRuzQCR1q_3TduT3-RO-GXEgXeD0NUmwZEBG1r8NjKh0T3PdBVF51xliQn2x5oMaXmfRVO6-viSRL-dN_XSBTSUNxyCw6IeiBxbVJDIffxXA2Tn1veaSFP2RTxAIn1Kg3R8FoL98M8bXE9UO6ESUCjReS9eu56jHpDljuYqr_07ZUoVKdCI2JxKodxiO12ON6fxxGnhb9_eGDKThipKYdQjrG4uLKBti-QoMj-iV1VtSpTnvV6cgdrTFY_wcmq7sees-ldkOQBqixfiXgLo_S1yOAV_ULQr2qTw2LtsAEEVCfDUjh2jn-dspDjRxlCCDYacdZjHn_Y8pMS8cG3MYukY1UFrie8ZxWx9UQM37jWdTzhidObW-zCqwRnCutut4xvUp_h4yo1y-rb5ZlLw8FwbS1KVeQXCp1vxxh6Pnt1a5rL4pIbJ04tHjB0yj0JjY6QLSixaa8PqKVvZSWSdAe6g_OsKzE8DhhLhfplhgcgQLY3MVZQEWSaguiA4mO9SYRw04uva1VFEujMmB0JNhwzsvX6IRL9tNnDjfUGYj-XPHR_GlFu-2nWw-opHaadQpH3BX3qo6KHsFaJRox4MgEqjE9jyy6eZecTlr-pdsf833FCa_xE_Urt9YaoypL7lAGuFZI8Ax4-gRXQx-YcMcJhF7TgUYAorY5aGmK2YAexpJ_lZXyZa2hZ7O5Do1C-rnhAm6B6I-izapHSanrQTEyVfi_0tlfQX10qpjivt4Max-Axju3YNcibviKe5sMup7nUq1pAvjz_PKjaz7e1_sC1-9rgyAqTE8uLTy2hkZV7OnUyU_EHLsZZH4ljXvF-FfQIDCUXad-Jzt1jkM6D1-5GWk90EqWY03eEYFiM1fpk7qlDMWQ-_tbaV3Wwb_ZFV1AeYmzoqoUhhUd-nT7jqWPgJ8I6Vjpizd2sRPZKD-zGEnqkuWEeAUvMCZaKgD3jr5nOSDw5YktRlb_gsKudQBLj4aRh5NJQVvegxv4pIy_LrG2XNeY8UagRqp8JmL0RZRDxcDNhZtegvID90ddKITMJ7mTjcOevtvcMmNf_8Xc9vpKCxbDbPPhLnsmcvubfwI912DBPgFB-vZjncTtIwvQVncdEI0mytvtTj0f6mVkcd5RVS9eYZBQn5yBFFxM-nJCEKrI9CSIsV4GL5BsRfY1MNF4LlaoD2aO0U1kh7UNbWu3vpptlunqslbVZYlbTU5iVZKHoRnJ6xyXV1kWnnQNOjwAFvos5BQcSYV4Yn7ZQiXEWP2EKB0mVErALMY7Cvx-Yc8TLKDSaZlLupocHZYVjtsKj18SRZl61vmffCH3aZb1zucqt9JNmk8kzULZK0bkyQ0F6wYqnhiYgKAS5aESeaKLT7QfGdq-9UB68SE29NrLYSzJvIpJ7x2yC4vTIdnzd29U13lJjEoGo6ScsgNC7Iz4mjWpmrGVSHkRnXhHFTk4rTtYlFMWJzTo9Yb05uCWbUUF1SyNqAcSLRGD8XbbGmNrZHu1OdXaj9hC8XVj94hKiyW-FaTKN0VRm0DI-7zNb-_IgQsqtRdy-WfqVUl_bXp2AnXVciEw40k0shKqN6e3GJZ2dtcZbJmJMfti_kSUQB0Rww_4qhc8fft7_krD6zQppSLAlTpRLfypGQ8EzBVgXFvrjLfFG7QT5Afv2qvpsiZLDqYhT7vokbPidGYMqXehrF63CuCc_UWUKLCtdUgV9nzW-A9Tbg_0zk3F_TPk14F95J0OJwnQGELK_twE4pv18E9mJY2hDn5b3qHDT08nsLlfQED3JsDVJPuSKc0JAOKJg5FTpgKJ-K5_OY_v6p7lMeVxzyvqkVDrNS5xThvWfOwxu5Z1Tpi-0f8t5Cq1pGV8PewmLJONTTBn0geReX7hG7LW8oJKhDsw-CxMOrtzWozH57JZz4xKgWl3_xrtXDOh2mzWcG5vFQ8deU2fZyXUo_YMvzrQtlZBq238LmwKsyH-1_xbndA4pwfNUeHkMop9LH82J4623PFqx08SsAfuUdJB4CWpk21Tsx2PSQZpQw-yvLG26QegMmY5f8fh14MtmcnlAhNaFhXV_yjdeCpd2_qAdE4qQ1W8VCBHQnvEg2OMeF6lDPZAtGVZsSfSlNcsm5IOu-NZL3zRBpiFGZJcqBLzNtTUkvBkFzw4g1bqNOYDgZnKNJeW1fgRiLlK6u6xtrOR0L00WFj_dAV1PdNh-o3_XuzdGSSlhDtS9cFROs4rs2IwlCCS_wStY1Uz1mGO8Hg_jRuKr6wAVUlYcFCO_Zl2IvsrSFW-ZsSZRnLjhBx0f5p8pAmL4Un_VOalrZ3tV_krB9dfofmNUTkGxs8fOrHIWof6rpSiWWY2cgCdlXNFy5kujm4h8CsiOb_5jSkdha3aszsNoq1JKDWEq6DZTdsWatbEVNxo2tgeB0EoRILezJIFv_wRaG0j389T4dh8E7gkDzPAP3n2DPfexIFL05fN97a6gdev1jwBYdclIr6zkdoK597rPOVh2GDeNwTSQQ-jPFXmECQYbGkTnZ-zczpu_-cZIjp6JrNy6shW2tqrqOJoug-gNs0ehIBb91QWLPWQhUmmy5r2QSkKgeotf9yUuFFQL2CQ3e-fBRROxoWLL-RHOQw4DWdFA5jAwAwa3mubtNCAGv-YCTVeCu0S0jiOSz2AZx3UzIWAMDrxTPRfubZlBMd1Ds5_BwmRPvqY8lOcI4Zries6rDyc3d2nFtTChHsrpZsOUv4RyTPLL41rjy2-B7-sl7Zop4fgeQNXL4lpGZuArY_FOnt2dbGgKUR6w5qiIrgC8ECBu3keFmroGH8WGQZ9yzXg6exAasy4vo1NQkxbuZOuD3blNZ-xpOLtoTjJyuaDcQZrPgx_ApMrhBY-yKw-auXKqxDvTuH9MZACqvGu-QMFuMqCx6Lq2Hpr9e3ODxDo9HOhWdUDnmm66WoXTKeNapWVe4Puu-8o_dZuSmJHz9JI7GH24hR4lxOFaCIJKt8q0sQ4YmP92bVaBZKxG382gLKcAHIYBJaGA1h3jmnpfj_-ynp_c2vS0Kr6FWwld_9RMsFG5-7BtcZIBxGT1aEVwIIOys5054wh306JiOwvJuFrBAfYfw-3RpVL5K69Ak_oNbRN9G411wSbkFenU96EyDGOMpx4W0YtGolLY0bwKcFNQts9KrACG0su3qw93E1SIjIVamvh--PDmseE7UE7iqCy0InRcHy4UdscW33q7qXaUjLM3durPRXINs85hAn69P56uEe0ONuQjVY1ZYnW8xqdV0UHTWRfdAz0iAYZpW6wo52F_d7EDLW0tpXo4I0iZU5FUGkxJMOux4ZH20iwATkYjz-XqUh1pdvgyUn9kQcfneBD0D59IFOBOZsk6HtrhgwGPr3tdUGlD8q9TRrS31xBu5KhWgRiCzbqKLhHtkf50uey1JIV4Ivrdsjgs_1d5sEi_gjwVH1j4tlI65m1NvkaqbqSix4UqnsHsoz4LUzyASAXmtRHrh8LU-3XutQqxX8GRcvIG2ZjIbxZ_yIQmPx6hKDu6SJ1-oR78n0rTyWxJIVs_plgu8L7Alv202mKt7dzRopa6QkiRzsRIqFXY--iiCAZJ6D0huxbqAWaKY3lMRwSaywSr13aom3IOvRJpyMDqznz7rgOSBORhaRsuosuYdULXHfh6cObZ0RUMAqcWj1xJPtSsoOOh7T4SqcJcM73zjc_FhXEVd-vZvEr5ZGP9jtx6Lw1yMldtyPCDneFTB2wYE689DYfkIxqQJNhD508Wyz2zc6IJYvdG0H3N37EHq3LRa8VTyrq9BpHcUH5ujKgCIKinaBrOEfR8NYHV-7jqVqrULOpp2ljaMSssPL_271rSS0NnOk_cX8uAvnWZfXLmIrQVtPc6kOOChJfcQWn8Tf1nc06wDwM_jM4adejPbcI1HSebFrd7ml4cHUMqMCWEE1_2D1v32pGWUnqzz5EvN7_RMTRUDrg5UOTBiJK6WEoLHygercL0TFFZDRl1qnQ3sUffUy2jleuW9BwyrA-ErMZvMlHGBzj3wEmr_hBjAGsDhYF8LJBZ9oe2XuHi75akNvKKdUB1v73M';

const _wire1792 =
    'BAQEBAQEBAQEBAQEZIbMiy1Ql5rCDFFgKfCvD4RIH3dmnHH6DzYmuxEJdZSdVARCdxdfDIvIATdR83PODtfnramf_PCMnjf6LMbqMvQ4uUMYInNfOdJY0GVCgfZYnUj5CoQnM3voH_n40z61fXIEnqST4pJzIGKPLik1PyiUZCTSAjGhINfEbiceM810HC85VUQ2LVpLfw9gDKBvTTNuQ_ZWt_fgJlhhbkPumwT-OUUyc8UgI22exec9-g4oN1ZSlmX8tx0wgzCUO-C5mg1CmjZ_CCpxL6lOo99iOAcKX9VA09Nx2Nzr8irqsfb64VkS1VA-bCZ-ZxbK90DSpzKGhx8r7MF-eqQp62puPl2f4fWGc8IFwk6jZnPl2CkEd3rBEAXiGmhTW_JkN0sAZPkaQwa2n_N7wAeDoho-VkMCivwqiUsXP0e15qEJOQM_ZaI83C0_LmrspSI-X4MMmempjceaXOiv3XK889mrcuHVzEot2N1foLASwu98bz90d-dBvZkhqjhoGCagn3rnapkslNrxkCuD5a7njA3D4fjJa9_MrGN8qbYsO3Izcx5YylzUXK7MA78O7w6crSnB0GiKc3PoMd4KpX8z2fkAfu1BK85iigbXqbfdqcKHZajOyS_b73BPqcCpj8yMpOxmU3ESjLrlC6ZuGAk49t0nq7UVU_xW1GBIG-bQvY1AzEJpAGoZifHxozxDcaTTszvrKVaGjWSxgDEyPjrfuSXytCjwR6K3020UHZUYWMuNAdu-rhTL4VA2xMQ52Zj2MvIsy-lqyOOpPPSip3-YRTfpfrx5iRGiCCFb8tsKDPpB6cWvJdzrDMltoMIdlYybpkOUSAVjrHm5Ott17HgSe9UpVCiKqsvgBqwSalWti98IulbkE8Y1YySxuvR0sunxqlVIM0KjupOqn8HW7SkAaH3JvRKGvC_lODm35Pu16EzAILUNe1m4gncO7dSSm6knQH0ll6ITlWx08_doeug5cWpm_yFA8HYuNq-kjPnIfaY_94yfZFCdHvZ6eJyX2ZlWee-X0dyGxXoSFaRQRrOIDbFvwsv3H6ldOl8FWbv0w437L8w94n-N8lYikkLP_0DYB9VQ8DDiOiFwHsv-6H-P1YnhOYwOFlM5sXI8pNri_nwSLSW83whHkv-MRqQHLpRsvAcIv32DONd8-WlGG_rRGSY2mmUet3LDfaY1mEx5vSrIpvs1QcrzSlv0mWtRMUg1-tKSyhdX287M55TaIZPB1Unlg40qOLc4Vx32nWtDZaweXo_YvSrhgkvbXxc5mDZAwp40N_VKMR9BVhCdhG4AI0saS7XYYjw1iMWePrZna4jvtHsoLEXsVvPVLK6PzjtQy-IUUliGRA70nHRTG3X-PHobUC7nC-c9nsy1FWXGT0XbOYuV3xznkeq5Vbbd33MOdCXnY1HjnqN2BcN8yJYTJV6kBOq3cpGYcNOaCC1hccU1ZG3nV_RZi7Io20oQTxkiw327_FRLstP6a-cP9YKUbiszgMuqEt5vwfJTRMNAz4P6Bp1o9GM5LsOBH8ClI17dCt2qMcseQx83cNsNjH_p5_4aaBU8qpOE8hU26fTrJO1Xez_Eps7921gNfojEORYD-Pk0QE1jq7VpmqpWjpj0LbII91iSqmX5hdn4WafkGBIsvyC9k_g-EdIeWwjohEnpzLHT5sTVcX0nTIzH9ESxmwReVWDXgqgOlvjpf_EMjm43xFetP0n1HzHXtZd7WRoaWiY7sSsVkMy6AHCnmky8m0YCA5KCJoW-ICDrvafDXyqzwSRB0DlDybrEDaRe5veyoRukAfXUeimCGpG72fcy7HUpd7aQ7Y_tj1qhS90NljIJh8LfssZlMRMRiKB3wGy6OnKmqxI24zMllSMLdTMaJVY4sZtsXmKLQyhD_ZcKkwzwfoyDl2SCKHw9OJez3o1BfAK_K_DjWce93TKaz0jZFQRCmndydGMKol-Tx34NuXdvMZBO6mabnj2_bX-aL3UXtf1oWyNSOJEUUlZdTKTzjMJ8Sd2GmsZkmQDGBvn6rxHWNdC8uVhpLFNPSVcePwtDoQijaL9eL3WevUvIPJocQldzsdxF-Emgt6sCd5T_HFlbUIr3gnuNG2wZXNb6eYg5SyqMeR5X-66EOMnp8u_HVYNMvO_y62BWGTCHnHJmLIMQnLuTKEvsUByE1Pm82idVQUUp9uGiVE8VrDhudflEaluDt7VkVm6HnXKTUK2QeQw_2puqA4v7XOV4Ae05g7nR8eXiRnZ1yvnFDi98jiZq8BqdQmmzHleeMIYz9lS6uFyYnipvU0wiEzuNoDYF7oDwce-6jzkDfYzbk9zx-nu4jS-avG9dVRt6lSf7Atez_UltwWHAPS2Utyu1XHgkChiG4aC7p8LDhOduJcAXi8fSjaCE4734-Waq-JGbAsKmTP0_bgE';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final key = parseHexBytes(_vectorKeyHex);

  test('the embedded seal key is 32 bytes of hex', () {
    expect(speedtestSealKeyHex.length, 64);
    expect(parseHexBytes(speedtestSealKeyHex).length, 32);
  });

  test('the empty-plaintext vector opens to an empty token', () async {
    final raw = decodeSpeedtestWire(_wireEmpty);
    expect(raw.length, 28);
    expect(await openSealedToken(raw, key), '');
  });

  test('the single-byte vector opens to x', () async {
    final raw = decodeSpeedtestWire(_wireOne);
    expect(raw.length, 29);
    expect(await openSealedToken(raw, key), 'x');
  });

  test('the 37-byte placeholder vector opens to the recorded token', () async {
    final raw = decodeSpeedtestWire(_wireToken);
    expect(raw.length, 65);
    expect(
      await openSealedToken(raw, key),
      'fc-token-placeholder-value-0123456789',
    );
  });

  test('the 4096-byte vector opens to 4096 A bytes', () async {
    final raw = decodeSpeedtestWire(_wireFourK);
    expect(raw.length, 4124);
    final plain = await openSealedToken(raw, key);
    expect(plain.length, 4096);
    expect(
      plain.codeUnits.every((unit) => unit == 0x41),
      isTrue,
      reason: 'every plaintext byte must be 0x41',
    );
  });

  test('the 1792-byte vector opens and keeps its length', () async {
    final raw = decodeSpeedtestWire(_wire1792);
    expect(raw.length, 1820);
    expect((await openSealedToken(raw, key)).length, 1792);
  });

  test('a flipped ciphertext byte fails the tag', () async {
    final raw = Uint8List.fromList(decodeSpeedtestWire(_wireToken));
    // Flip a bit inside the ciphertext region (after the 12-byte nonce).
    raw[20] ^= 0x01;
    await expectLater(
      openSealedToken(raw, key),
      throwsA(
        isA<SpeedtestTokenException>().having(
          (error) => error.error,
          'error',
          SpeedtestTokenError.tampered,
        ),
      ),
    );
  });

  test('a seal under a foreign key fails as tampered', () async {
    final foreign = parseHexBytes(
      '0000000000000000000000000000000000000000000000000000000000000000',
    );
    await expectLater(
      openSealedToken(decodeSpeedtestWire(_wireOne), foreign),
      throwsA(
        isA<SpeedtestTokenException>().having(
          (error) => error.error,
          'error',
          SpeedtestTokenError.tampered,
        ),
      ),
    );
  });

  test('a wire shorter than nonce plus tag is malformed', () async {
    await expectLater(
      openSealedToken(Uint8List(27), key),
      throwsA(
        isA<SpeedtestTokenException>().having(
          (error) => error.error,
          'error',
          SpeedtestTokenError.malformed,
        ),
      ),
    );
  });

  group('endpoint helper', () {
    test('a trailing slash on the base never doubles', () {
      expect(
        speedtestEndpoint('https://speed.example.com/', 'ping').toString(),
        'https://speed.example.com/ping',
      );
      expect(
        speedtestEndpoint('https://speed.example.com', 'bootstrap').toString(),
        'https://speed.example.com/bootstrap',
      );
    });

    test('a base path is kept', () {
      expect(
        speedtestEndpoint('https://speed.example.com/st/', 'download')
            .toString(),
        'https://speed.example.com/st/download',
      );
    });
  });
}
