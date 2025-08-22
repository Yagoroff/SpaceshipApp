//
//  SBTAppsPagesViewControllerDelegate.swift
//  BPMApp
//
//  Created by Игорь Пенкин on 03.12.2021.
//

import Foundation

protocol SBTAppsPagesViewControllerDelegate: AnyObject {
    
    /**
     Called when the number of pages is updated.
     
     - parameter pageViewController: the SBTAppsPagesViewController instance
     - parameter count: the total number of pages.
     */
    func appsPagesViewController(pageViewController: SBTAppsPagesViewController, didUpdatePageCount count: Int)
    
    /**
     Called when the current index is updated.
     
     - parameter pageViewController: the SBTAppsPagesViewController instance
     - parameter index: the index of the currently visible page.
     */
    func appsPagesViewController(pageViewController: SBTAppsPagesViewController, didUpdatePageIndex index: Int)
}
